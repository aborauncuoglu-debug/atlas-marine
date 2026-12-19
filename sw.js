const CACHE_NAME = "atlas-shell-v49";
const APP_SHELL = ["./", "./index.html", "./manifest.webmanifest", "./atlas-icon.svg", "./atlas-logo.svg", "./supabase-config.js"];

self.addEventListener("install", event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(APP_SHELL)));
  self.skipWaiting();
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith("atlas-shell-") && key !== CACHE_NAME).map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", event => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin) return;

  // Always check the network first for HTML/navigation so the installed app
  // cannot keep showing an obsolete welcome screen indefinitely.
  if (request.mode === "navigate" || url.pathname.endsWith("/index.html") || url.pathname === "/atlas-marine/") {
    event.respondWith((async () => {
      try {
        const response = await fetch(request, { cache: "no-store" });
        if (response.ok) {
          const cache = await caches.open(CACHE_NAME);
          await cache.put("./index.html", response.clone());
        }
        return response;
      } catch (error) {
        // Only the app's real home page may use the offline shell.
        // Never substitute index.html for a versioned test page: that
        // disguises a failed navigation as an old application release.
        if (url.pathname === "/atlas-marine/" || url.pathname.endsWith("/index.html")) {
          return (await caches.match("./index.html")) || Response.error();
        }
        return new Response("ATLAS sayfası şu anda ağa erişemiyor. İnternet bağlantısını kontrol edip yeniden deneyin.", {
          status: 503,
          headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" }
        });
      }
    })());
    return;
  }

  event.respondWith(caches.match(request).then(cached => cached || fetch(request).then(response => {
    if (response.ok) {
      const copy = response.clone();
      caches.open(CACHE_NAME).then(cache => cache.put(request, copy));
    }
    return response;
  })));
});
