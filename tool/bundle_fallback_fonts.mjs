import { constants } from "node:fs";
import { access, copyFile, mkdir, readFile, rename, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";

const FONT_ORIGIN = "https://fonts.gstatic.com/s/";
const FONT_LICENSES = "https://raw.githubusercontent.com/google/fonts/main/ofl/";

export async function bundleFallbackFonts(release, cache, variant) {
  // Flutter embeds the versioned font paths for its Unicode fallback resolver.
  // Mirror that exact set so user-entered names render offline in every script.
  const files = variant === "wasm" ? ["main.dart.js", "main.dart.wasm"] : ["main.dart.js"];
  const bundles = await Promise.all(files.map((file) => readFile(join(release, file), "latin1")));
  const urls = new Set(bundles.flatMap((bundle) =>
    bundle.match(/(?:noto[a-z0-9]*|roboto)\/v\d+\/[A-Za-z0-9._-]+\.woff2/g) ?? [],
  ));
  if (urls.size === 0) throw new Error("Could not find Flutter's fallback font paths.");

  const fonts = JSON.parse(await readFile(join(release, "assets", "FontManifest.json"), "utf8"));
  const includesRoboto = fonts.some(({ family }) => family === "Roboto");
  const paths = [...urls].filter((url) => !includesRoboto || !url.startsWith("roboto/"));
  const families = new Set(paths.map((url) => url.split("/")[0]));
  const queue = [
    ...paths.map((path) => [path, FONT_ORIGIN + path]),
    ...[...families].map((family) => [
      `${family}/OFL.txt`,
      `${FONT_LICENSES}${family}/OFL.txt`,
    ]),
  ];
  const destination = join(release, "fallback-fonts");
  console.log(`Preparing ${paths.length} local Flutter fallback fonts.`);

  await Promise.all(Array.from({ length: 12 }, async () => {
    for (;;) {
      const item = queue.pop();
      if (!item) return;
      const [path, url] = item;
      const local = join(cache, path);
      const output = join(destination, path);
      if (!await access(local, constants.R_OK).then(() => true, () => false)) {
        const response = await fetch(url, { signal: AbortSignal.timeout(30_000) });
        if (!response.ok) throw new Error(`Could not retrieve font resource ${url}: ${response.status}.`);
        const bytes = Buffer.from(await response.arrayBuffer());
        if (path.endsWith(".woff2") && bytes.toString("ascii", 0, 4) !== "wOF2") {
          throw new Error(`Invalid WOFF2 resource ${url}.`);
        }
        await mkdir(dirname(local), { recursive: true });
        const partial = `${local}.${process.pid}.partial`;
        await writeFile(partial, bytes);
        await rename(partial, local);
      }
      await mkdir(dirname(output), { recursive: true });
      await copyFile(local, output);
    }
  }));
}
