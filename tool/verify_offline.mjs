import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { createReadStream } from "node:fs";
import { mkdir, mkdtemp, readFile, rm, stat, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { extname, join, resolve, sep } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { fileURLToPath } from "node:url";

const chrome = process.argv[2] ?? process.env.CHROME_EXECUTABLE ?? "chromium";
const screenshots = process.env.CHIPIN_SCREENSHOTS_DIR;
const deployedUrl = process.env.CHIPIN_VERIFY_URL;
const release = fileURLToPath(new URL("../build/web/", import.meta.url)).replace(/[\\/]$/, "");
const mimeTypes = new Map([
  [".html", "text/html"],
  [".js", "text/javascript"],
  [".json", "application/json"],
  [".png", "image/png"],
  [".wasm", "application/wasm"],
  [".woff2", "font/woff2"],
]);

await stat(join(release, "chipin-sw.js"));
const index = await readFile(join(release, "index.html"), "utf8");
const scopePath = index.match(/<base href="([^"]+)">/)?.[1];
assert(scopePath?.startsWith("/") && scopePath.endsWith("/"), "Build has no rooted base href.");
const server = createServer(async (request, response) => {
  const pathname = decodeURIComponent(new URL(request.url, "http://localhost").pathname);
  const relative = pathname.slice(scopePath.length) || "index.html";
  const file = resolve(release, relative);
  if (pathname.startsWith(scopePath) && file.startsWith(release + sep)) {
    const entry = await stat(file).catch(() => null);
    if (entry?.isFile()) {
      response.writeHead(200, {
        "Content-Type": mimeTypes.get(extname(file)) ?? "application/octet-stream",
        "Content-Length": entry.size,
        "Cache-Control": "no-store",
      });
      createReadStream(file).pipe(response);
      return;
    }
  }
  response.writeHead(404).end();
});
if (!deployedUrl) {
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
}
const appUrl = deployedUrl ?? `http://127.0.0.1:${server.address().port}${scopePath}`;
const origin = new URL(appUrl).origin;

const profile = await mkdtemp(join(tmpdir(), "chipin-offline-test-"));
const browser = spawn(chrome, [
  "--headless",
  "--remote-debugging-pipe",
  "--no-first-run",
  "--no-default-browser-check",
  "--disable-background-networking",
  `--user-data-dir=${profile}`,
  "about:blank",
], { stdio: ["ignore", "ignore", "inherit", "pipe", "pipe"] });
const browserStopped = new Promise((resolve) => {
  browser.once("close", resolve);
  browser.once("error", resolve);
});

const outstanding = new Map();
const responses = [];
const external = new Set();
let fileChooser;
let nextId = 0;
let partialOutput = "";
browser.stdio[4].setEncoding("utf8");
browser.stdio[4].on("data", (chunk) => {
  const messages = (partialOutput + chunk).split("\0");
  partialOutput = messages.pop();
  for (const message of messages) {
    const event = JSON.parse(message);
    if (event.id) {
      const command = outstanding.get(event.id);
      if (command) {
        outstanding.delete(event.id);
        if (event.error) command.reject(new Error(event.error.message));
        else command.resolve(event.result);
      }
    } else if (event.method === "Network.responseReceived") {
      responses.push(event.params.response);
    } else if (event.method === "Network.requestWillBeSent") {
      const url = new URL(event.params.request.url);
      if (/^https?:$/.test(url.protocol) && url.origin !== origin) external.add(url.href);
    } else if (event.method === "Page.fileChooserOpened") {
      fileChooser = event.params;
    }
  }
});

function send(method, params = {}, sessionId) {
  const id = ++nextId;
  return new Promise((resolve, reject) => {
    const timeout = setTimeout(() => {
      outstanding.delete(id);
      reject(new Error(`Timed out waiting for Chromium command ${method}.`));
    }, 60_000);
    outstanding.set(id, {
      resolve(value) { clearTimeout(timeout); resolve(value); },
      reject(error) { clearTimeout(timeout); reject(error); },
    });
    browser.stdio[3].write(JSON.stringify({ id, method, params, sessionId }) + "\0");
  });
}

browserStopped.then((reason) => {
  for (const command of outstanding.values()) {
    command.reject(new Error(`Chromium exited before verification finished: ${reason}`));
  }
  outstanding.clear();
});

async function waitFor(condition, message, timeout = 45_000) {
  const deadline = Date.now() + timeout;
  while (Date.now() < deadline) {
    if (await condition()) return;
    await delay(150);
  }
  throw new Error(message);
}

try {
  const { targetId } = await send("Target.createTarget", { url: "about:blank" });
  const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
  const page = (method, params) => send(method, params, sessionId);
  const evaluate = async (expression) => {
    const result = await page("Runtime.evaluate", {
      expression,
      awaitPromise: true,
      returnByValue: true,
    });
    if (result.exceptionDetails) throw new Error(result.exceptionDetails.exception.description);
    return result.result.value;
  };
  await page("Page.enable");
  await page("Emulation.setDeviceMetricsOverride", {
    width: 393,
    height: 759,
    deviceScaleFactor: 2.75,
    mobile: false,
  });
  await page("Network.enable");
  await page("Network.setCacheDisabled", { cacheDisabled: true });
  await page("Page.navigate", { url: appUrl });
  const hasFlutterView = "Boolean(document.querySelector('flutter-view, flt-glass-pane'))";
  await waitFor(() => evaluate(hasFlutterView), "Flutter failed to start online.");
  await waitFor(
    () => evaluate("Boolean(navigator.serviceWorker.controller)"),
    "The release service worker did not take control of the page.",
    deployedUrl ? 120_000 : 45_000,
  );
  async function capture(name) {
    if (!screenshots) return;
    await mkdir(screenshots, { recursive: true });
    const shot = await page("Page.captureScreenshot", { format: "png" });
    await writeFile(join(screenshots, name + ".png"), Buffer.from(shot.data, "base64"));
  }
  async function tap(x, y) {
    await page("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
    await page("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
    await page("Input.dispatchMouseEvent", { type: "mouseMoved", x: 6, y: 750 });
    await delay(380);
  }
  async function writeText(text) {
    await page("Input.insertText", { text });
    await delay(160);
  }
  const journal = () => evaluate(`new Promise((resolve, reject) => {
    const open = indexedDB.open("chipin.ledger.v2");
    open.onerror = () => reject(open.error);
    open.onsuccess = () => {
      const db = open.result;
      const read = db.transaction("events").objectStore("events").getAll();
      read.onerror = () => reject(read.error);
      read.onsuccess = () => resolve(read.result.map(JSON.parse));
      db.close();
    };
  })`);
  await capture("01-welcome");
  const manifest = await page("Page.getAppManifest");
  assert.equal(JSON.parse(manifest.data).name, "ChipIn");
  assert.equal(JSON.parse(manifest.data).display, "standalone");
  const installability = await page("Page.getInstallabilityErrors");
  assert.deepEqual(installability.installabilityErrors, []);

  // Prevent network access so an uncached request cannot pass the test.
  if (deployedUrl) {
    await page("Network.emulateNetworkConditions", {
      offline: true,
      latency: 0,
      downloadThroughput: 0,
      uploadThroughput: 0,
    });
  } else {
    await new Promise((resolve) => server.close(resolve));
  }
  const offlineUrl = appUrl + "?offline=1";
  await page("Page.navigate", { url: offlineUrl });
  await waitFor(
    () => evaluate(`location.href === ${JSON.stringify(offlineUrl)} && ${hasFlutterView}`),
    "Flutter failed to start with its origin unavailable.",
  );
  assert(responses.some(({ url, fromServiceWorker }) => url === offlineUrl && fromServiceWorker));
  assert(responses.some(({ url, fromServiceWorker }) => url.endsWith("/main.dart.js") && fromServiceWorker));
  assert(responses.some(({ url, fromServiceWorker }) => url.endsWith("/canvaskit.wasm") && fromServiceWorker));
  assert.equal(await evaluate(`(async () => {
    const cacheName = (await caches.keys()).find((key) => key.startsWith("chipin:"));
    const font = (await (await caches.open(cacheName)).keys()).find(
      (request) => request.url.includes("/fallback-fonts/notocoloremoji/") &&
        request.url.endsWith(".woff2"),
    );
    const bytes = new Uint8Array(await (await fetch(font.url)).arrayBuffer(), 0, 4);
    return String.fromCharCode(...bytes);
  })()`), "wOF2");

  // The viewport is fixed to the Android reference app's content dimensions.
  await delay(500);
  await tap(196, 407); // New group
  await capture("46-new-group-no-keyboard");
  await tap(196, 88);
  await writeText("Cabin trip");
  await tap(355, 28); // NEXT
  for (const name of ["Blair", "Casey", "Alex"]) {
    await tap(110, 87);
    await writeText(name);
    await tap(364, 28); // ADD
  }
  await capture("05-people-added");
  await tap(354, 28); // CREATE
  await waitFor(async () => (await journal()).length === 1, "Group creation did not persist while offline.");
  assert.deepEqual((await journal())[0].group.members.map((person) => person.name), ["Blair", "Casey", "Alex"]);
  await capture("06-group-empty");
  await tap(238, 77); // Expenses
  await capture("07-expenses-empty");
  await tap(349, 715); // Add
  await capture("08-add-menu");
  await tap(349, 487); // New expense
  await capture("09-expense-new");
  await tap(83, 82);
  await writeText("Groceries");
  await tap(342, 161); // Amount
  await writeText("27.55");
  await tap(25, 236); // By
  await tap(104, 315); // Alex
  await tap(358, 28); // SAVE
  await waitFor(async () => (await journal()).length === 2, "The expense did not save while offline.");
  assert.equal(Object.values((await journal())[1].patch.entries.items)[0].amount, 2755);
  await capture("25-expense-list");
  await tap(349, 715); // Add
  await tap(349, 564); // New payment
  await tap(342, 110); // Amount
  await writeText("4.00");
  await tap(30, 187); // From
  await tap(108, 379); // Blair
  await tap(30, 242); // To
  await tap(108, 355); // Alex
  await tap(358, 28); // SAVE
  await waitFor(async () => (await journal()).length === 3, "The payment did not save while offline.");
  assert.equal(Object.values((await journal())[2].patch.entries.items)[0].amount, 400);
  await capture("30-payment-and-expense");
  await tap(152, 77); // Overview
  await capture("31-group-overview");

  await page("Page.setInterceptFileChooserDialog", { enabled: true });
  await tap(369, 28); // Group options
  await tap(300, 87); // Add group photo
  await tap(155, 674); // Choose from gallery
  await waitFor(() => fileChooser?.backendNodeId, "The browser photo picker did not open.");
  await page("DOM.setFileInputFiles", {
    files: [join(release, "icons", "Icon-512.png")],
    backendNodeId: fileChooser.backendNodeId,
  });
  await delay(750);
  await capture("131-local-photo-crop");
  await tap(362, 28); // SAVE crop
  await waitFor(async () => (await journal()).length === 4, "The cropped photo did not save offline.");
  await capture("132-local-photo-saved");
  const original = await journal();
  assert(original[3].patch.photo.startsWith("data:image/png"));

  const reopenUrl = appUrl + "?offline=2";
  await page("Page.navigate", { url: reopenUrl });
  await waitFor(
    () => evaluate(`location.href === ${JSON.stringify(reopenUrl)} && ${hasFlutterView}`),
    "Flutter failed to reopen after offline edits.",
  );
  assert.deepEqual(await journal(), original);
  await delay(500);
  await tap(369, 28); // Group options
  await tap(300, 136); // Group history
  await capture("group-history");
  await tap(163, 119); // Payments filter
  await capture("payment-history");
  await tap(327, 167); // Restore before the recorded payment
  await capture("restore-confirmation");
  for (const [key, code] of [["Tab", 9], ["Tab", 9], ["Enter", 13]]) {
    await page("Input.dispatchKeyEvent", { type: "keyDown", key, code: key, windowsVirtualKeyCode: code });
    await page("Input.dispatchKeyEvent", { type: "keyUp", key, code: key, windowsVirtualKeyCode: code });
  }
  await waitFor(async () => (await journal()).length === 5, "The offline restore did not append a record.");
  const restored = await journal();
  const paymentId = Object.keys(original[2].patch.entries.items)[0];
  assert.deepEqual(restored.slice(0, 4), original);
  assert.equal(restored[4].restoreBefore, 3);
  assert.deepEqual(restored[4].patch, {
    photo: null,
    entries: { items: { [paymentId]: null } },
  });
  await capture("group-restored");
  assert.deepEqual([...external], [], "Application made requests to external origins.");
  console.log(`ChipIn installability, offline group, expense, payment and photo creation, restart, rollback, and offline fonts verified at ${appUrl}.`);
} finally {
  server.close();
  browser.kill();
  await browserStopped;
  await rm(profile, { recursive: true, force: true, maxRetries: 3, retryDelay: 150 });
}
