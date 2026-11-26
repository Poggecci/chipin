import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFile, readFile, readdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { bundleFallbackFonts } from "./bundle_fallback_fonts.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
const { values } = parseArgs({
  options: {
    "base-href": { type: "string", default: "/" },
    "output": { type: "string", default: "build/web" },
    "variant": { type: "string", default: "wasm" },
    "html-first": { type: "boolean" },
  },
});
const { output, variant } = values;
if (!/^build\/[a-zA-Z0-9_-]+$/.test(output) ||
    !/^\/(?:[a-zA-Z0-9_-]+\/)*$/.test(values["base-href"]) ||
    !["canvaskit", "wasm", "webparagraph"].includes(variant)) {
  throw new Error(
    "Usage: node tool/build_pwa.mjs [--base-href /chipin/] [--output build/preview] " +
    "[--variant canvaskit|wasm|webparagraph] [--html-first]",
  );
}
const outputDirectory = join(root, output);
const buildArgs = ["build", "web", "--release", "--no-web-resources-cdn",
  "--output", output, "--base-href", values["base-href"]];
if (variant === "wasm") buildArgs.push("--wasm", "--enable-wasm-deferred-loading", "-O4");
else buildArgs.push("--no-wasm-dry-run");

const build = process.platform === "win32"
  ? spawnSync(`flutter ${buildArgs.join(" ")}`, { cwd: root, shell: true, stdio: "inherit" })
  : spawnSync("flutter", buildArgs, { cwd: root, stdio: "inherit" });
if (build.error) throw build.error;
if (build.status !== 0) process.exit(build.status ?? 1);

const indexPath = join(outputDirectory, "index.html");
const index = await readFile(indexPath, "utf8");
const startupMarker = "<!-- CHIPIN_PWA_STARTUP -->";
if (!index.includes(startupMarker)) throw new Error("PWA startup marker missing from index.html.");
const startup = await readFile(join(root, "tool", "pwa_startup.js"), "utf8");
let indexHtml = index.replace(
  startupMarker,
  () => `<script>\n${startup}</script>`,
);
const startupAttributes = [];
if (variant === "webparagraph") startupAttributes.push('data-prefer-web-paragraph="true"');
if (values["html-first"]) startupAttributes.push('data-start-on-interaction="true"');
if (startupAttributes.length) {
  const shell = 'id="chipin-startup"';
  if (!indexHtml.includes(shell)) throw new Error("ChipIn startup shell is missing.");
  indexHtml = indexHtml.replace(shell, `${shell} ${startupAttributes.join(" ")}`);
}
await writeFile(indexPath, indexHtml);

// Flutter's web renderers read the lighter web fonts. The original TrueType files remain
// available to the PDF exporter and Flutter's native test runner.
const fontManifest = join(outputDirectory, "assets", "FontManifest.json");
const families = JSON.parse(await readFile(fontManifest, "utf8"));
const roboto = families.find(({ family }) => family === "Roboto");
if (!roboto) throw new Error("Roboto is missing from the Flutter font manifest.");
await Promise.all(roboto.fonts.map(async (font) => {
  font.asset = font.asset.replace(/\.ttf$/, ".woff2");
  await copyFile(join(root, font.asset), join(outputDirectory, "assets", font.asset));
}));
await writeFile(fontManifest, JSON.stringify(families));

await bundleFallbackFonts(outputDirectory, join(root, ".dart_tool", "chipin-fonts"), variant);

async function listAssets(directory, prefix = "") {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const path = prefix + entry.name;
    if (variant !== "wasm" && path.startsWith("main.dart") && /\.(?:mjs|wasm)$/.test(path)) {
      continue;
    }
    if (path.startsWith("canvaskit/")) {
      const stable = /^canvaskit\/(?:chromium(?:\/|$)|canvaskit\.)/.test(path);
      const skwasm = /^canvaskit\/skwasm(?:_heavy)?\./.test(path);
      const webParagraph = /^canvaskit\/webparagraph(?:\/|$)/.test(path);
      if (!stable && !(variant === "wasm" && skwasm) && !(variant === "webparagraph" && webParagraph)) {
        continue;
      }
    }
    if (entry.isDirectory() && !entry.name.startsWith(".")) {
      files.push(...await listAssets(join(directory, entry.name), path + "/"));
    } else if (entry.isFile() && !entry.name.startsWith(".") &&
      !/^(chipin-sw\.js|pwa_startup\.js|flutter(?:_service_worker|_bootstrap)?\.js|.*\.(?:map|symbols))$/.test(entry.name)) {
      files.push(path);
    }
  }
  return files;
}

const assets = (await listAssets(outputDirectory))
  .filter((path) => path !== "index.html")
  .sort();
const precache = [];
for (const path of assets) {
  const bytes = await readFile(join(outputDirectory, path));
  const digest = createHash("sha256").update(bytes).digest("base64");
  const urlPath = path.split("/").map(encodeURIComponent).join("/");
  precache.push([urlPath, `sha256-${digest}`]);
}

const worker = await readFile(join(root, "tool", "chipin-sw.js"), "utf8");
const release = JSON.stringify(precache);
const version = createHash("sha256")
  .update(JSON.stringify([indexHtml, release, worker]))
  .digest("hex")
  .slice(0, 20);
await writeFile(join(outputDirectory, "chipin-sw.js"), [
  `const BUILD_VERSION = ${JSON.stringify(version)};`,
  `const PRECACHE_FILES = ${release};`,
  // Hosts can modify HTML on the way to a browser. Bundle the exact shell
  // alongside its precache manifest so both come from the same release.
  `const INDEX_HTML = ${JSON.stringify(indexHtml)};`,
  worker,
].join("\n"));

console.log(`ChipIn release ${version} is ready in ${output} (${assets.length} offline assets).`);
