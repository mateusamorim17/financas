// Guarda a página para o app abrir sem internet. Com internet, busca sempre a versão mais nova primeiro.
const CAIXA = 'financas-2248fcad4146', PAGINA = './';
// O GitHub Pages deixa cada arquivo guardado no navegador por 10 minutos. Aqui a página é sempre conferida com o site.
const fresco = u => new Request(u, { cache: 'reload' });
self.addEventListener('install', e => e.waitUntil(caches.open(CAIXA).then(c => c.addAll([PAGINA, 'manifest.webmanifest', 'icone-192.png'].map(fresco))).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('financas-') && k !== CAIXA).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('message', e => { if (e.data === 'versao') e.ports[0]?.postMessage('2248fcad4146'); });
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin || !u.href.startsWith(self.registration.scope)) return;   // o que é do Supabase passa direto
  const pagina = e.request.mode === 'navigate';
  e.respondWith((async () => {
    const caixa = await caches.open(CAIXA), guardada = () => caixa.match(pagina ? PAGINA : e.request, { ignoreSearch: true });
    try {
      const espera = new Promise((_, no) => setTimeout(no, 4000)), r = await Promise.race([pagina ? fetch(u.href, { cache: 'no-cache', redirect: 'manual' }) : fetch(e.request), pagina ? espera : new Promise(() => {})]);
      if (r.ok && !u.search) caixa.put(pagina ? PAGINA : e.request, r.clone());
      return r;
    } catch { return await guardada() || Response.error(); }
  })());
});
