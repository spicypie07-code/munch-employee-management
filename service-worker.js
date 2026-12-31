"use strict";

/*
 * Munch Bakery app shell cache.
 * Only same-origin navigation and static assets are cached.
 * Supabase requests, authentication, employee data and shared documents
 * are intentionally never cached by this service worker.
 */
const CACHE_NAME = "munch-app-shell-v1";
const APP_ENTRY = "./index.html";

self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => cache.add(APP_ENTRY))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(key => key !== CACHE_NAME).map(key => caches.delete(key))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET") return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  // Keep the live Supabase-backed application data online-only.
  if (url.pathname.includes("/rest/") || url.pathname.includes("/auth/") || url.pathname.includes("/storage/")) return;

  if (request.mode === "navigate") {
    event.respondWith(
      fetch(request)
         .then(async response => {
          if (response && response.ok) {
            const copy = response.clone();
            const cache = await caches.open(CACHE_NAME);
            await cache.put(APP_ENTRY, copy);
          }
          return response;
        })
        .catch(async () => (await caches.match(APP_ENTRY)) || Response.error())
    );
    return;
  }

  if (url.pathname.includes("/assets/")) {
    event.respondWith(
      caches.match(request).then(cached => {
        const fresh = fetch(request).then(async response => {
          if (response && response.ok) {
            const copy = response.clone();
            const cache = await caches.open(CACHE_NAME);
            await cache.put(request, copy);
          }
          return response;
        });
        return cached || fresh;
      })
    );
  }
});
