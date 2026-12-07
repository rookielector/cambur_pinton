'use strict';

const CACHE_VERSION = '1.2.0+3';
const CACHE_NAME = `cambur-pinton-offline-${CACHE_VERSION}`;

const CORE_ASSETS = [
  './',
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'manifest.json',
  'pitch_detector.js',
  'favicon.png',
  'version.json',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
  'icons/Icon-maskable-192.png',
  'icons/Icon-maskable-512.png',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/NOTICES',
  'assets/shaders/ink_sparkle.frag',
  'assets/shaders/stretch_effect.frag',
];

const OPTIONAL_CANVASKIT_ASSETS = [
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
  'canvaskit/chromium/canvaskit.js',
  'canvaskit/chromium/canvaskit.wasm',
];

async function collectDynamicAssets() {
  const urls = new Set();

  try {
    const manifestRes = await fetch('assets/AssetManifest.bin.json', {
      cache: 'no-cache',
    });
    if (manifestRes.ok) {
      const manifest = await manifestRes.json();
      for (const key of Object.keys(manifest)) {
        urls.add(`assets/${key}`);
      }
    }
  } catch (err) {
    console.warn('[SW] Failed to read AssetManifest.bin.json:', err);
  }

  try {
    const fontRes = await fetch('assets/FontManifest.json', {
      cache: 'no-cache',
    });
    if (fontRes.ok) {
      const fonts = await fontRes.json();
      for (const family of fonts) {
        if (Array.isArray(family.fonts)) {
          for (const fontEntry of family.fonts) {
            if (fontEntry && fontEntry.asset) {
              urls.add(`assets/${fontEntry.asset}`);
            }
          }
        }
      }
    }
  } catch (err) {
    console.warn('[SW] Failed to read FontManifest.json:', err);
  }

  return Array.from(urls);
}

async function cacheUrlsSafely(cache, urls) {
  await Promise.allSettled(
    urls.map(async (url) => {
      const request = new Request(url, { cache: 'reload' });
      const response = await fetch(request);
      if (response.ok) {
        await cache.put(request, response);
      }
    })
  );
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      const dynamicAssets = await collectDynamicAssets();
      const requiredAssets = Array.from(
        new Set([...CORE_ASSETS, ...dynamicAssets])
      );

      await cache.addAll(requiredAssets);
      await cacheUrlsSafely(cache, OPTIONAL_CANVASKIT_ASSETS);
      await self.skipWaiting();
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const cacheNames = await caches.keys();
      await Promise.all(
        cacheNames
          .filter(
            (name) =>
              (name.startsWith('cambur-pinton-offline-') &&
                name !== CACHE_NAME) ||
              name.startsWith('flutter-')
          )
          .map((name) => caches.delete(name))
      );
      await self.clients.claim();
    })()
  );
});

async function fetchWithTimeout(request, timeoutMs) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(request, { signal: controller.signal });
  } finally {
    clearTimeout(timer);
  }
}

async function handleNavigationRequest(request) {
  const cache = await caches.open(CACHE_NAME);
  try {
    const networkResponse = await fetchWithTimeout(request, 2500);
    if (networkResponse && networkResponse.ok) {
      cache.put('index.html', networkResponse.clone());
      return networkResponse;
    }
  } catch (_) {
    // Offline or slow connection: fall back immediately to cached app shell.
  }

  const cachedIndex =
    (await cache.match('index.html')) ||
    (await cache.match('./')) ||
    (await caches.match(request, { ignoreSearch: true }));

  return cachedIndex || Response.error();
}

async function handleAssetRequest(request) {
  const cache = await caches.open(CACHE_NAME);
  const cached =
    (await cache.match(request)) ||
    (await cache.match(request, { ignoreSearch: true }));

  if (cached) {
    return cached;
  }

  try {
    const networkResponse = await fetch(request);
    if (networkResponse && networkResponse.ok) {
      cache.put(request, networkResponse.clone());
    }
    return networkResponse;
  } catch (_) {
    return Response.error();
  }
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.protocol !== 'http:' && url.protocol !== 'https:') return;

  // Never intercept the service worker script itself.
  if (
    url.origin === self.location.origin &&
    (url.pathname.endsWith('/sw.js') ||
      url.pathname.endsWith('/flutter_service_worker.js'))
  ) {
    return;
  }

  if (request.mode === 'navigate') {
    event.respondWith(handleNavigationRequest(request));
    return;
  }

  const isSameOrigin = url.origin === self.location.origin;
  const isCacheableExternal =
    url.hostname === 'www.gstatic.com' ||
    url.hostname === 'fonts.gstatic.com';

  if (isSameOrigin || isCacheableExternal) {
    event.respondWith(handleAssetRequest(request));
  }
});
