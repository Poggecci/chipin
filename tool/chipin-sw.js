// The build script prepends the release version, asset manifest, and HTML shell.
const SCOPE = new URL(self.registration.scope);
const CACHE_PREFIX = `chipin:${SCOPE.pathname}:`;
const CACHE_NAME = `${CACHE_PREFIX}${BUILD_VERSION}`;
const PRECACHE_URLS = new Set(
  PRECACHE_FILES.map(([path]) => new URL(path, SCOPE).href),
);

self.addEventListener("install", (event) => {
  event.waitUntil(installRelease());
});

async function installRelease() {
  const cache = await caches.open(CACHE_NAME);
  try {
    const resources = PRECACHE_FILES.map(
      ([path, integrity]) => new Request(new URL(path, SCOPE), {
        cache: "reload",
        integrity,
      }),
    );
    await cache.addAll(resources);
  } catch (error) {
    await caches.delete(CACHE_NAME);
    throw error;
  }
  // Updated releases wait for tabs using the previous release to close.
}

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const expired = (await caches.keys()).filter(
      (name) => name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME,
    );
    await Promise.all(expired.map((name) => caches.delete(name)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET" || request.headers.has("range")) return;

  const url = new URL(request.url);
  if (url.origin !== SCOPE.origin || !url.pathname.startsWith(SCOPE.pathname)) return;

  url.search = "";
  if (PRECACHE_URLS.has(url.href)) {
    event.respondWith(fromRelease(url.href, request));
  } else if (request.mode === "navigate") {
    event.respondWith(new Response(INDEX_HTML, {
      headers: { "Content-Type": "text/html; charset=utf-8" },
    }));
  }
});

async function fromRelease(url, request) {
  const cache = await caches.open(CACHE_NAME);
  return (await cache.match(url)) ?? fetch(request);
}
