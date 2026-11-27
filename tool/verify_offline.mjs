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
const release = resolve(process.env.CHIPIN_VERIFY_RELEASE ??
  fileURLToPath(new URL("../build/web/", import.meta.url)));
const forceJavaScript = process.env.CHIPIN_VERIFY_FORCE_JS === "1";
const mimeTypes = new Map([
  [".html", "text/html"],
  [".js", "text/javascript"],
  [".mjs", "text/javascript"],
  [".json", "application/json"],
  [".png", "image/png"],
  [".wasm", "application/wasm"],
  [".woff2", "font/woff2"],
]);

await stat(join(release, "chipin-sw.js"));
const index = await readFile(join(release, "index.html"), "utf8");
const htmlFirst = index.includes('data-start-on-interaction="true"');
const hasWasm = index.includes('"compileTarget":"dart2wasm"');
const renderer = process.env.CHIPIN_VERIFY_RENDERER ??
  (hasWasm && !forceJavaScript ? "skwasm" : "canvaskit");
assert(["canvaskit", "webparagraph", "skwasm"].includes(renderer));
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
  ...(process.env.CHIPIN_VERIFY_TEXT_CLUSTER === "1" ? ["--enable-blink-features=ExtendedTextMetrics"] : []),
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
  if (forceJavaScript) {
    await page("Page.addScriptToEvaluateOnNewDocument", {
      source: `{
        // Disable the loader's WasmGC probe while preserving CanvasKit's Wasm.
        const validate = WebAssembly.validate;
        WebAssembly.validate = (bytes, ...args) => bytes?.length === 15 && bytes[11] === 95
          ? false : validate(bytes, ...args);
      }`,
    });
  }
  await page("Emulation.setDeviceMetricsOverride", {
    width: 393,
    height: 759,
    deviceScaleFactor: 2.75,
    mobile: false,
  });
  await page("Network.enable");
  await page("Network.setCacheDisabled", { cacheDisabled: true });
  async function navigate(url) {
    await page("Page.navigate", { url });
    if (htmlFirst) {
      await waitFor(
        () => evaluate(`location.href === ${JSON.stringify(url)} &&
          document.getElementById('chipin-open')?.hidden === false`),
        "The HTML entry screen did not appear.",
      );
      assert(await evaluate(`!performance.getEntriesByType("resource").some(
        ({ name }) => /main\\.dart|canvaskit|skwasm/.test(name))`));
      await evaluate("document.getElementById('chipin-open').click()");
    }
    await waitFor(
      () => evaluate(`location.href === ${JSON.stringify(url)} &&
        Boolean(document.querySelector('flutter-view, flt-glass-pane')) &&
        !document.getElementById('chipin-startup')`),
      `Flutter failed to start at ${url}.`,
    );
  }
  await navigate(appUrl);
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
  async function submitInput(kind = "key") {
    if (kind === "key") {
      const enter = { key: "Enter", code: "Enter", windowsVirtualKeyCode: 13 };
      await page("Input.dispatchKeyEvent", { ...enter, type: "keyDown" });
      await page("Input.dispatchKeyEvent", { ...enter, type: "keyUp" });
    } else {
      assert(await evaluate(`(() => {
        let input = document.activeElement;
        while (input?.shadowRoot?.activeElement) input = input.shadowRoot.activeElement;
        if (!(input instanceof HTMLInputElement)) return false;
        const options = {bubbles: true, composed: true, cancelable: true};
        const event = ${JSON.stringify(kind)} === "lineBreak"
          ? new InputEvent("beforeinput", {...options, inputType: "insertLineBreak"})
          : new KeyboardEvent("keydown", {...options, key: "Enter"});
        return !input.dispatchEvent(event);
      })()`), "The mobile Enter event did not reach the active Flutter input.");
    }
    await delay(380);
  }
  const journal = () => evaluate(`new Promise((resolve, reject) => {
    const open = indexedDB.open("chipin.ledger");
    open.onerror = () => reject(open.error);
    open.onsuccess = () => {
      const db = open.result;
      const read = db.transaction("events").objectStore("events").getAll();
      read.onerror = () => reject(read.error);
      read.onsuccess = () => resolve(read.result.map((row) => {
        if (!(row instanceof Uint8Array)) throw new Error("Expected a binary journal row");
        return Array.from(row);
      }));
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
  await navigate(offlineUrl);
  assert(responses.some(({ url, fromServiceWorker }) => url === offlineUrl && fromServiceWorker));
  const hasCachedResponse = (pattern) =>
    responses.some(({ url, fromServiceWorker }) => fromServiceWorker && pattern.test(new URL(url).pathname));
  assert(hasCachedResponse(renderer === "skwasm" ? /\/main\.dart\.wasm$/ : /\/main\.dart\.js$/));
  const engine = {
    canvaskit: /\/canvaskit\/(?:chromium\/)?canvaskit\.wasm$/,
    webparagraph: /\/canvaskit\/webparagraph\/canvaskit\.wasm$/,
    skwasm: /\/canvaskit\/skwasm(?:_heavy)?\.wasm$/,
  };
  assert(hasCachedResponse(engine[renderer]), `Expected cached ${renderer} renderer.`);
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
  await submitInput("namedKey"); // NEXT
  await tap(110, 87);
  for (const [name, action] of [["Blair", "lineBreak"], ["Casey", "key"], ["Alex", "namedKey"]]) {
    await writeText(name);
    await submitInput(action); // ADD and keep the input focused
  }
  await capture("05-people-added");
  await submitInput(); // CREATE with the participant field empty
  await waitFor(async () => (await journal()).length === 1, "Group creation did not persist while offline.");
  await capture("06-group-empty");
  await tap(238, 77); // Expenses
  await capture("07-expenses-empty");
  await tap(349, 715); // Add
  await capture("08-add-menu");
  await tap(349, 487); // New expense
  await capture("09-expense-new");
  await tap(83, 82);
  await writeText("Groceries");
  await submitInput(); // Move focus from title to amount
  await writeText("27.55");
  await submitInput(); // Finish amount editing
  await tap(25, 236); // By
  await tap(104, 315); // Alex
  await tap(358, 28); // SAVE
  await waitFor(async () => (await journal()).length === 2, "The expense did not save while offline.");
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
  await capture("30-payment-and-expense");
  await tap(152, 77); // Overview
  await capture("31-group-overview");

  // This route loads its code for the first time while the origin is offline.
  const isReportChunk = ({ url }) => /\/main\.dart\.js_\d+\.part\.js$|\/main\.dart.+\.wasm$/.test(url);
  assert(!responses.some(isReportChunk), "Report code loaded before opening a report.");
  await tap(196, 340); // Settle up
  await tap(130, 731); // Summary
  await waitFor(
    () => responses.some((response) => isReportChunk(response) && response.fromServiceWorker),
    "The deferred report code did not load from the offline cache.",
  );
  await evaluate(`(() => {
    // Capture the browser download fallback without opening a native share dialog.
    Object.defineProperty(navigator, "canShare", { value: () => false });
    document.addEventListener("click", (event) => {
      const link = event.target.closest?.("a[download]");
      if (!link?.href.startsWith("blob:")) return;
      event.preventDefault();
      window.chipInExportedPdf = fetch(link.href)
        .then((response) => response.blob())
        .then(async (blob) => [link.download, blob.type, await blob.slice(0, 5).text()]);
    }, { capture: true });
  })()`);
  await capture("offline-summary");
  await tap(349, 715); // Share PDF
  await capture("offline-summary-share");
  await waitFor(
    () => evaluate("Boolean(window.chipInExportedPdf)"),
    "The summary did not export a PDF while offline.",
    10_000,
  );
  assert.deepEqual(await evaluate("window.chipInExportedPdf"), ["Cabin trip.pdf", "application/pdf", "%PDF-"]);
  await tap(28, 28); // Back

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

  const reopenUrl = appUrl + "?offline=2";
  await navigate(reopenUrl);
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
  assert.deepEqual(restored.slice(0, 4), original);
  await capture("group-restored");

  await navigate(appUrl + "?offline=transfer");
  await evaluate(`(() => {
    Object.defineProperty(navigator, "canShare", {
      value: ({ files }) => !window.forceGroupDownload &&
        files?.length === 1 && files[0].type === "text/plain",
    });
    Object.defineProperty(navigator, "share", {
      value: async ({ files }) => {
        if (!navigator.userActivation.isActive) throw new Error("No share activation");
        window.sharedGroup = [files[0].name, await files[0].text()];
      },
    });
    document.addEventListener("click", (event) => {
      const link = event.target.closest?.("a[download]");
      if (!link?.download.endsWith(".chipin.txt")) return;
      event.preventDefault();
      window.downloadedGroup = fetch(link.href)
        .then((response) => response.text())
        .then((text) => [link.download, text]);
    }, { capture: true });
  })()`);
  await tap(369, 28); // Group options
  await tap(300, 280); // Export group
  await tap(150, 674); // Share group file
  await waitFor(() => evaluate("Boolean(window.sharedGroup)"), "The group did not reach Web Share.", 5000);
  const [filename, contents] = await evaluate("window.sharedGroup");
  assert.equal(filename, "Cabin trip.chipin.txt");
  assert.match(contents, /^ChipIn group\n[A-Za-z0-9+/]+=*$/);
  await evaluate("window.forceGroupDownload = true");
  await tap(369, 28); // Group options
  await tap(300, 280); // Export group
  await tap(150, 674); // Share group file falls back to download
  await waitFor(() => evaluate("Boolean(window.downloadedGroup)"), "The share fallback did not download.", 5000);
  assert.deepEqual(await evaluate("window.downloadedGroup"), [filename, contents]);
  const transferFile = join(profile, filename);
  await writeFile(transferFile, contents);

  fileChooser = undefined;
  await tap(28, 28); // Groups drawer
  await tap(219, 200); // Add group
  await capture("group-import-menu");
  await tap(150, 731); // Import group
  await waitFor(() => fileChooser?.backendNodeId, "The browser group file picker did not open.", 5000);
  await page("DOM.setFileInputFiles", {
    files: [transferFile],
    backendNodeId: fileChooser.backendNodeId,
  });
  await waitFor(async () => (await journal()).length === 6, "The shared group did not import offline.", 5000);
  assert.deepEqual((await journal()).slice(0, 5), restored);
  await capture("group-imported");

  await evaluate(`(() => {
    // Intercept the mail app handoff and the PNG download inside the test browser.
    window.open = (url) => {
      window.feedbackEmail = url;
      window.feedbackEmailActivated = navigator.userActivation.isActive;
    };
    document.addEventListener("click", (event) => {
      const link = event.target.closest?.("a[download]");
      if (link?.download !== "chipin-feedback.png") return;
      event.preventDefault();
      window.feedbackPng = fetch(link.href)
        .then((response) => response.arrayBuffer())
        .then((file) => Array.from(new Uint8Array(file, 0, 8)));
    }, { capture: true });
  })()`);
  const feedbackText = "Offline feedback & screenshots + café";
  await tap(28, 28); // Groups drawer
  await tap(118, 310); // Feedback
  await capture("feedback-form");
  await tap(105, 570); // Feedback text field
  await writeText(feedbackText);
  await tap(195, 728); // Submit feedback
  await delay(450); // Let the feedback overlay close behind the review dialog.
  await capture("feedback-review");
  await tap(150, 504); // Download screenshot
  await waitFor(() => evaluate("Boolean(window.feedbackPng)"), "Feedback screenshot was not downloaded.", 5000);
  assert.deepEqual(await evaluate("window.feedbackPng"), [137, 80, 78, 71, 13, 10, 26, 10]);
  await tap(290, 566); // Open email
  await waitFor(() => evaluate("Boolean(window.feedbackEmail)"), "Feedback did not open an email draft.", 5000);
  const draft = new URL(await evaluate("window.feedbackEmail"));
  assert.equal(draft.protocol, "mailto:");
  assert.equal(draft.pathname, "alejandro.cruzado@upr.edu");
  assert.equal(draft.searchParams.get("subject"), "ChipIn feedback");
  assert.equal(draft.searchParams.get("body"), feedbackText);
  assert.equal([...draft.searchParams.keys()].length, 2);
  assert.equal(await evaluate("window.feedbackEmailActivated"), true);

  assert.deepEqual([...external], [], "Application made requests to external origins.");
  console.log(`ChipIn installability, offline group, expense, payment and photo creation, PDF export, restart, rollback, group transfer, feedback draft and screenshot, and offline fonts verified at ${appUrl}.`);
} finally {
  server.close();
  browser.kill();
  await browserStopped;
  await rm(profile, { recursive: true, force: true, maxRetries: 3, retryDelay: 150 });
}
