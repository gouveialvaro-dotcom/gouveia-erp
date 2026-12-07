// Service worker do app de campo da Segurança (escopo /campo).
//
// - Página /campo: rede primeiro, com cópia guardada para abrir sem internet.
// - Arquivos de /_next/static: cache primeiro (o nome muda a cada versão).
// - /api: nunca passa pelo cache; o próprio app guarda os dados no IndexedDB.
//
// A cada deploy o nome do cache muda pela data de instalação; caches antigos
// são apagados na ativação.

const CACHE = "gouveia-campo-v1";
const PAGINA = "/campo";

self.addEventListener("install", (evento) => {
  evento.waitUntil(
    caches
      .open(CACHE)
      .then((cache) =>
        cache.addAll([PAGINA, "/campo.webmanifest", "/campo-icone-192.png", "/campo-icone-512.png"])
      )
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (evento) => {
  evento.waitUntil(
    caches
      .keys()
      .then((nomes) => Promise.all(nomes.filter((n) => n !== CACHE).map((n) => caches.delete(n))))
      .then(() => self.clients.claim())
  );
});

// A página manda a lista do que já carregou (JS e CSS do Next) para guardar.
self.addEventListener("message", (evento) => {
  const dados = evento.data;
  if (!dados || dados.tipo !== "precache" || !Array.isArray(dados.urls)) return;
  const urls = dados.urls.filter((u) => {
    try {
      const url = new URL(u);
      return url.origin === self.location.origin && !url.pathname.startsWith("/api/");
    } catch {
      return false;
    }
  });
  evento.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.all(
        urls.map((u) =>
          cache.match(u).then((existe) => (existe ? null : cache.add(u).catch(() => null)))
        )
      )
    )
  );
});

self.addEventListener("fetch", (evento) => {
  const req = evento.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname.startsWith("/api/")) return;

  if (req.mode === "navigate") {
    evento.respondWith(
      fetch(req)
        .then((resposta) => {
          if (resposta.ok) {
            const copia = resposta.clone();
            caches.open(CACHE).then((cache) => cache.put(PAGINA, copia));
          }
          return resposta;
        })
        .catch(() => caches.match(PAGINA).then((r) => r || Response.error()))
    );
    return;
  }

  if (url.pathname.startsWith("/_next/static/") || url.pathname.startsWith("/campo")) {
    evento.respondWith(
      caches.match(req).then(
        (guardado) =>
          guardado ||
          fetch(req).then((resposta) => {
            if (resposta.ok) {
              const copia = resposta.clone();
              caches.open(CACHE).then((cache) => cache.put(req, copia));
            }
            return resposta;
          })
      )
    );
  }
});
