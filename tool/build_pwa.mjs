import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFile, readFile, readdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { bundleFallbackFonts } from "./bundle_fallback_fonts.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
const outputDirectory = join(root, "build", "web");
const buildArgs = ["build", "web", "--release", "--no-web-resources-cdn"];

if (process.argv.length > 2) {
  const [option, path] = process.argv.slice(2);
  if (
    option !== "--base-href" ||
    process.argv.length !== 4 ||
    !/^\/(?:[a-zA-Z0-9_-]+\/)*$/.test(path)
  ) {
    throw new Error("Usage: node tool/build_pwa.mjs [--base-href /chipin/]");
  }
  buildArgs.push("--base-href", path);
}

const build = process.platform === "win32"
  ? spawnSync(`flutter ${buildArgs.join(" ")}`, { cwd: root, shell: true, stdio: "inherit" })
  : spawnSync("flutter", buildArgs, { cwd: root, stdio: "inherit" });
if (build.error) throw build.error;
if (build.status !== 0) process.exit(build.status ?? 1);

const indexPath = join(outputDirectory, "index.html");
const index = await readFile(indexPath, "utf8");
const startupMarker = "<!-- CHIPIN_PWA_STARTUP -->";
if (!index.includes(startupMarker)) throw new Error("PWA startup marker missing from index.html.");
const indexHtml = index.replace(
  startupMarker,
  '<script src="pwa_startup.js" defer></script>',
);
await writeFile(indexPath, indexHtml);
await copyFile(join(root, "tool", "pwa_startup.js"), join(outputDirectory, "pwa_startup.js"));
await bundleFallbackFonts(outputDirectory, join(root, ".dart_tool", "chipin-fonts"));

async function listAssets(directory, prefix = "") {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const path = prefix + entry.name;
    // The JavaScript build may use either of the stable CanvasKit variants.
    if (path.startsWith("canvaskit/") && !/^canvaskit\/(?:chromium(?:\/|$)|canvaskit\.)/.test(path)) {
      continue;
    }
    if (entry.isDirectory() && !entry.name.startsWith(".")) {
      files.push(...await listAssets(join(directory, entry.name), path + "/"));
    } else if (entry.isFile() && !entry.name.startsWith(".") &&
      !/^(chipin-sw\.js|flutter_service_worker\.js|.*\.(?:map|symbols))$/.test(entry.name)) {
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

console.log(`ChipIn release ${version} is ready in build/web (${assets.length} offline assets).`);
