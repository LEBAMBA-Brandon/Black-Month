// Service worker de Black Month Science (section 9.3).
//
// - Met en cache l'appli dès la première visite (donc dès l'inscription) à
//   partir de precache_manifest.json, généré par `--web-content-hash`.
// - Fichiers hachés (main.dart.<hash>.wasm...) : cache d'abord, ils ne
//   changent jamais. index.html et flutter_bootstrap.js : réseau d'abord.
// - Ne touche JAMAIS à /api/ (données vivantes, cookies) ni à /f/ (pages des
//   fiches servies par le backend).
//
// BUILD_VERSION est remplacé à chaque build par tool/stamp_service_worker.dart :
// ce fichier change donc à chaque déploiement, ce qui déclenche la mise à jour.
'use strict';

const BUILD_VERSION = '__BUILD_VERSION__';
const CACHE_PREFIX = 'bm-app-';
const CACHE_NAME = CACHE_PREFIX + BUILD_VERSION;
const NETWORK_TIMEOUT_MS = 4000;

// Toujours revalidés auprès du réseau (ils pointent vers les fichiers hachés).
const NETWORK_FIRST = new Set([
  'index.html',
  'flutter_bootstrap.js',
  'manifest.json',
  'pwa.js',
  'version.json',
]);

function scopePath(url) {
  const scope = new URL(self.registration.scope);
  return url.pathname.startsWith(scope.pathname)
    ? url.pathname.slice(scope.pathname.length)
    : url.pathname;
}

self.addEventListener('install', function (event) {
  event.waitUntil(
    (async function () {
      const cache = await caches.open(CACHE_NAME);
      const urls = ['./', 'index.html', 'splash.css', 'pwa.js', 'logo.svg'];
      try {
        const response = await fetch('precache_manifest.json', { cache: 'no-store' });
        if (response.ok) {
          const manifest = await response.json();
          for (const entry of manifest.entries || []) {
            // Les moteurs canvaskit/skwasm (plusieurs Mo, une variante par
            // navigateur) sont mis en cache au premier usage, pas tous d'avance.
            if (!entry.url.startsWith('canvaskit/')) urls.push(entry.url);
          }
        }
      } catch (error) {
        // Pas de manifeste : le cache se remplira au fil des requêtes.
      }
      // Un fichier en échec ne doit pas faire échouer toute l'installation.
      await Promise.allSettled(urls.map(function (url) { return cache.add(url); }));
      // Première installation : rien à remplacer, on active tout de suite.
      if (!self.registration.active) await self.skipWaiting();
    })()
  );
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    (async function () {
      const names = await caches.keys();
      await Promise.all(
        names
          .filter(function (name) { return name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME; })
          .map(function (name) { return caches.delete(name); })
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('message', function (event) {
  if (event.data && event.data.type === 'SKIP_WAITING') self.skipWaiting();
});

async function networkFirst(request, fallbackUrl) {
  const cache = await caches.open(CACHE_NAME);
  try {
    const response = await Promise.race([
      fetch(request),
      new Promise(function (_, reject) {
        setTimeout(function () { reject(new Error('timeout')); }, NETWORK_TIMEOUT_MS);
      }),
    ]);
    if (response && response.ok) cache.put(fallbackUrl || request, response.clone());
    return response;
  } catch (error) {
    const cached = await cache.match(fallbackUrl || request);
    if (cached) return cached;
    throw error;
  }
}

async function cacheFirst(request) {
  const cache = await caches.open(CACHE_NAME);
  const cached = await cache.match(request);
  if (cached) return cached;
  const response = await fetch(request);
  if (response && response.ok) cache.put(request, response.clone());
  return response;
}

self.addEventListener('fetch', function (event) {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  const path = scopePath(url);
  if (path.startsWith('api/') || path.startsWith('f/')) return;

  // Navigation (/attente, /jeux...) : l'appli est une SPA, on sert index.html.
  if (request.mode === 'navigate') {
    event.respondWith(networkFirst(request, 'index.html'));
    return;
  }

  if (NETWORK_FIRST.has(path) || path === 'precache_manifest.json') {
    event.respondWith(networkFirst(request));
    return;
  }

  event.respondWith(cacheFirst(request));
});
