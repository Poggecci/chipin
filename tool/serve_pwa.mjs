import { createReadStream } from "node:fs";
import { readFile, stat } from "node:fs/promises";
import { createServer } from "node:http";
import { extname, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";
import { brotliCompress, constants, gzip } from "node:zlib";

const port = Number(process.argv[2] ?? 8080);
const output = process.argv[3] ?? "build/web";
if (!Number.isInteger(port) || port < 1 || port > 65535 ||
    !/^build\/[a-zA-Z0-9_-]+$/.test(output) || process.argv.length > 4) {
  throw new Error("Usage: node tool/serve_pwa.mjs [port] [build/preview]");
}
const root = resolve(fileURLToPath(new URL(`../${output}/`, import.meta.url)));
const index = await readFile(resolve(root, "index.html"), "utf8");
const scope = index.match(/<base href="([^"]+)">/)?.[1];
if (!scope?.startsWith("/") || !scope.endsWith("/")) {
  throw new Error("Build ChipIn with node tool/build_pwa.mjs before serving it.");
}

const types = new Map([
  [".html", "text/html; charset=utf-8"],
  [".js", "text/javascript; charset=utf-8"],
  [".mjs", "text/javascript; charset=utf-8"],
  [".json", "application/json"],
  [".wasm", "application/wasm"],
  [".png", "image/png"],
  [".woff2", "font/woff2"],
  [".otf", "font/otf"],
  [".ttf", "font/ttf"],
]);
const compressible = new Set([".html", ".js", ".mjs", ".json", ".wasm", ".otf", ".ttf"]);
const compressBrotli = promisify(brotliCompress);
const compressGzip = promisify(gzip);
const compressed = new Map();

function compressedBody(file, entry, encoding) {
  const key = `${encoding}:${file}`;
  const revision = `${entry.size}:${entry.mtimeMs}:${entry.ctimeMs}`;
  if (compressed.get(key)?.revision !== revision) {
    const body = readFile(file).then((bytes) => encoding === "br"
      ? compressBrotli(bytes, { params: { [constants.BROTLI_PARAM_QUALITY]: 8 } })
      : compressGzip(bytes));
    compressed.set(key, { revision, body });
    body.catch(() => {
      if (compressed.get(key)?.body === body) compressed.delete(key);
    });
  }
  return compressed.get(key).body;
}

function contentEncoding(header = "") {
  const qualities = new Map(header.split(",").map((entry) => {
    const [encoding, quality] = entry.trim().toLowerCase().split(/\s*;\s*/);
    return [encoding, quality === undefined ? 1 : Number(quality.slice(2))];
  }));
  const br = qualities.get("br") ?? 0;
  const gzip = qualities.get("gzip") ?? 0;
  if (br > 0 && br >= gzip) return "br";
  return gzip > 0 ? "gzip" : null;
}

createServer(async (request, response) => {
  if (request.method !== "GET" && request.method !== "HEAD") {
    response.writeHead(405, { Allow: "GET, HEAD" }).end();
    return;
  }
  try {
    const path = decodeURIComponent(new URL(request.url, "http://localhost").pathname);
    const relative = path.slice(scope.length) || "index.html";
    const file = resolve(root, relative);
    if (!path.startsWith(scope) || !file.startsWith(root + sep)) {
      response.writeHead(404).end();
      return;
    }
    const entry = await stat(file).catch(() => null);
    if (!entry?.isFile()) {
      response.writeHead(404).end();
      return;
    }
    const extension = extname(file);
    const encoding = entry.size >= 1024 && compressible.has(extension)
      ? contentEncoding(request.headers["accept-encoding"])
      : null;
    const body = encoding ? await compressedBody(file, entry, encoding) : null;
    response.writeHead(200, {
      "Content-Type": types.get(extension) ?? "application/octet-stream",
      "Content-Length": body?.length ?? entry.size,
      "Cache-Control": "no-cache, no-transform",
      "Vary": "Accept-Encoding",
      ...(body && { "Content-Encoding": encoding }),
    });
    if (request.method === "HEAD") response.end();
    else if (body) response.end(body);
    else createReadStream(file).on("error", () => response.destroy()).pipe(response);
  } catch {
    response.writeHead(400).end();
  }
}).listen(port, "127.0.0.1", () => console.log(`ChipIn preview at http://127.0.0.1:${port}${scope}`));
