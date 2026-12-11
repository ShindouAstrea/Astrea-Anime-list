# Astrea AnimeList

Lista de anime personal, sin la "basura" de la app de MyAnimeList. Funciona en
modo local o sincronizada con tu cuenta de MAL.

- **Mi lista:** tu lista por estado, con +1 episodio y edición rápida. Se guarda
  en el teléfono (SQLite) y, si conectas tu cuenta, se sincroniza con MAL.
- **Temporadas:** los animes que se estrenan en cada temporada, para agregarlos
  con un toque. También hay búsqueda.
- **Avisos:**
  - *Detectados:* anime nuevo anunciado, secuela de algo de tu lista o temporada
    de estreno confirmada o cambiada. Se detectan comparando el catálogo de MAL
    con la revisión anterior, así que no se pierden aunque no abras la app.
  - *Noticias:* el RSS de MAL filtrado: solo anuncios, sin cast, promos,
    juegos, live-action, etc.

## Configuración

1. En un navegador (el Client ID **no** se puede pedir desde la app de MAL),
   inicia sesión y entra a <https://myanimelist.net/apiconfig>. También se llega
   desde *Account Settings → API*. Pulsa **Create ID** y completa:
   - **App Type:** `android` (sin Client Secret; no elijas `web`)
   - **App Redirect URL:** `astrea-animelist://oauth`

   Después de guardar, el Client ID aparece al pulsar **Edit** en tu app.
2. Copia `config.example.json` como `config.json` y pega tu Client ID.
   `config.json` está en `.gitignore`.
3. Ejecuta:

   ```sh
   flutter run --dart-define-from-file=config.json
   ```

Sin Client ID la app abre en modo local, pero sin catálogo (temporadas,
búsqueda ni avisos detectados).

## Desarrollo

```sh
flutter test                                   # pruebas
dart run build_runner build                    # regenerar la base de datos (drift) tras cambiar tablas
dart run tool/check_news_feed.dart             # ver cómo clasifica el filtro las noticias actuales
```

### Estructura

```
lib/
  app/                  servicios, configuración y widgets compartidos
  core/db/              base de datos local (drift)
  core/mal/             API de MAL: login OAuth (PKCE plain), cliente HTTP, modelos
  features/list/        tu lista: edición local + sincronización con MAL
  features/seasons/     temporadas y búsqueda
  features/announcements/  detección de anuncios
  features/news/        RSS de noticias de MAL + filtro
  features/settings/    cuenta
```

### Cómo funciona la sincronización

- Todo cambio se guarda primero en local y queda marcado como pendiente.
- **Bajada incremental:** pide la lista ordenada por última modificación y se
  detiene al llegar a lo ya sincronizado (normalmente una sola petición).
- **Bajada completa:** la primera vez y cada 7 días; detecta lo que quitaste
  desde la web de MAL.
- **Conflictos:** gana el cambio más reciente.
- Se sincroniza al abrir la app, al volver a ella y al deslizar hacia abajo en
  Mi lista.

### Notas sobre la API de MAL

- MAL solo acepta PKCE con `code_challenge_method=plain`; por eso el login usa
  `flutter_web_auth_2` y no `flutter_appauth`, que siempre usa S256.
- Sin `fields=` la API solo devuelve id, título e imagen.
- El límite de peticiones no está publicado: el cliente espacia las peticiones
  (500 ms) y trata los 403/429 como límite alcanzado.
