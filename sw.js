const CACHE='finanz-app-v341-offline2';
const FILES=['./index.html','./manifest.webmanifest','./icon.png','./vendor/pdf.min.mjs','./vendor/pdf.worker.min.mjs'];
const shell=new URL('./index.html',self.registration.scope);
const root=new URL('./',self.registration.scope);
const assets=new Set(FILES.slice(1).map(p=>new URL(p,root).href));
self.addEventListener('install',event=>event.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES))));
self.addEventListener('activate',event=>event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('finanz-app-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',event=>{
 const req=event.request,u=new URL(req.url);
 if(req.method!=='GET'||u.origin!==root.origin)return;
 if(req.mode==='navigate'&&(u.pathname===root.pathname||u.pathname===shell.pathname)){
  event.respondWith((async()=>{try{const res=await fetch(req,{cache:'no-store'});if(res.ok&&!res.redirected&&res.headers.get('content-type')?.includes('text/html')&&!u.search){try{await (await caches.open(CACHE)).put(shell.href,res.clone());}catch{}}if(res.status>=500&&!u.search){const cached=await caches.match(shell.href,{cacheName:CACHE});if(cached)return cached;}return res;}catch{return (await caches.match(shell.href,{cacheName:CACHE}))||Response.error();}})());return;
 }
 if(assets.has(u.href))event.respondWith(fetch(req).catch(async()=>await caches.match(req,{cacheName:CACHE})||Response.error()));
});
