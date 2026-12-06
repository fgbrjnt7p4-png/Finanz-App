

const CACHE = 'finanz-app-v262-preview-safe';


const FILES = [
  './index.html',
  './manifest.webmanifest',
  './icon.png',
  './vendor/pdf.min.mjs',
  './vendor/pdf.worker.min.mjs'
];

self.addEventListener('install', event => {

  event.waitUntil(

    caches.open(CACHE)
      .then(cache => cache.addAll(FILES))
      .then(() => self.skipWaiting())

  );

});

self.addEventListener('activate', event => {

  event.waitUntil(

    caches.keys().then(keys =>

      Promise.all(

        keys.filter(key =>

          key.startsWith('finanz-app-')
          && key !== CACHE

        ).map(key => caches.delete(key))

      )

    ).then(() => self.clients.claim())

  );

});

self.addEventListener('fetch', event => {

  const request = event.request;

  if(request.method !== 'GET') return;

  const url = new URL(request.url);

  if(url.origin !== self.location.origin)
    return;

  if(!url.href.startsWith(
    self.registration.scope
  )) return;

  if(url.pathname.endsWith('/preview.html')) return;
  if(request.mode === 'navigate'){
    const root=new URL(self.registration.scope).pathname;
    if(url.pathname!==root && url.pathname!==root+'index.html')return;

    event.respondWith(

      fetch(request).then(async response => {

        if(response.ok){

          const cache =
            await caches.open(CACHE);

          await cache.put(
            './index.html',
            response.clone()
          );

        }

        return response;

      }).catch(() =>

        caches.open(CACHE).then(cache =>

          cache.match('./index.html')

        )

      )

    );

    return;

  }

  event.respondWith(

    fetch(request).catch(() =>

      caches.open(CACHE).then(async cache =>

        await cache.match(request)
        || Response.error()

      )

    )

  );

});
