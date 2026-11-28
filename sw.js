// v3 업데이트 - 이전 캐시 강제 무효화 및 오버레이 zip 추가
const CACHE_NAME = 'starcraft-helper-v3';

self.addEventListener('install', (e) => {
  self.skipWaiting();
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys.map((key) => caches.delete(key))
      );
    })
  );
  self.clients.claim();
});

// 항상 네트워크 최신 버전을 먼저 가져오도록 변경
self.addEventListener('fetch', (e) => {
  e.respondWith(
    fetch(e.request).catch(() => caches.match(e.request))
  );
});
