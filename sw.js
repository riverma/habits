/* Habits — offline service worker.
 * Cache-first: the whole app shell is precached, so it runs with no network.
 * Bump VERSION on every release so clients pick up new assets (see AGENTS.md). */
const VERSION = 'v1.0.1';
const CACHE = `habits-${VERSION}`;

const ASSETS = [
  "./",
  "index.html",
  "style.css",
  "script.js",
  "manifest.webmanifest",
  "icon-192.png",
  "icon-512.png",
  "icon-512-maskable.png",
  "apple-touch-icon.png",
  "fonts/caveat-latin.woff2",
  "fonts/caveat-latin-ext.woff2",
  "fonts/patrick-hand-latin.woff2",
  "fonts/patrick-hand-latin-ext.woff2",
];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(ASSETS)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET') return;
  e.respondWith(
    caches.match(e.request).then((hit) => hit || fetch(e.request).then((res) => {
      if (res.ok && new URL(e.request.url).origin === self.location.origin) {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(e.request, copy));
      }
      return res;
    }).catch(() => caches.match('index.html')))
  );
});
