// Keeps a copy of the app on the phone so it opens with no internet.
// Your records and sign-in never pass through here: they go straight to Supabase.
const CACHE = 'life-planner-2';
const FILES = ['./', 'config.js', 'supabase.js', 'manifest.webmanifest', 'icon-180.png', 'icon-192.png', 'icon-512.png'];
self.addEventListener('install', e => e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(k => Promise.all(k.filter(n => n.startsWith('life-planner-') && n !== CACHE).map(n => caches.delete(n)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return;
  const key = e.request.mode === 'navigate' ? './' : e.request;
  const net = () => fetch(key === './' ? new Request('./', { cache: 'no-cache' }) : new Request(e.request, { cache: 'no-cache' }));
  e.respondWith(caches.open(CACHE).then(async c => {
    const old = await c.match(key, { ignoreSearch: true });
    // The app page and config.js come fresh when online, so changes on GitHub show up on the next open.
    if (key === './' || url.pathname.endsWith('/config.js')) {
      const n = net().then(r => { if (r.ok && !r.redirected) c.put(key, r.clone()); return r; });
      if (!old) return n;
      e.waitUntil(n.catch(() => {}));
      return Promise.race([n.catch(() => old), new Promise(res => setTimeout(() => res(old), 3000))]);
    }
    const fresh = net().then(r => { if (r.ok && !r.redirected) c.put(key, r.clone()); return r; });
    if (old) { e.waitUntil(fresh.catch(() => {})); return old; }
    return fresh;
  }));
});
