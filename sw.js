const CACHE='meu-capital-v15';
const APP_SCOPE=new URL(self.registration.scope);
const APP_FILES=['./','./index.html','./manifest.webmanifest','./icon.svg'];

self.addEventListener('install',event=>{
  event.waitUntil(
    caches.open(CACHE)
      .then(cache=>cache.addAll(APP_FILES))
      .then(()=>self.skipWaiting())
  );
});

self.addEventListener('activate',event=>{
  event.waitUntil(
    caches.keys()
      .then(keys=>Promise.all(
        keys.filter(key=>key.startsWith('meu-capital-')&&key!==CACHE).map(key=>caches.delete(key))
      ))
      .then(()=>self.clients.claim())
  );
});

self.addEventListener('fetch',event=>{
  const request=event.request;
  if(request.method!=='GET')return;
  const url=new URL(request.url);
  // Never intercept Supabase, CDNs, or other origins.
  if(url.origin!==self.location.origin||!url.href.startsWith(APP_SCOPE.href))return;

  event.respondWith((async()=>{
    const cache=await caches.open(CACHE);
    try{
      const response=await fetch(request);
      if(response&&response.ok&&response.type!=='opaque'){
        await cache.put(request,response.clone());
      }
      return response;
    }catch(error){
      const cached=await cache.match(request);
      if(cached)return cached;
      if(request.mode==='navigate')return cache.match('./index.html');
      throw error;
    }
  })());
});
