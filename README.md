# Sotacaballorey · Backend

Reglas, servidor y base de datos de **Sotacaballorey**, una web para jugar al culo (o presidente) con baraja española, contra la máquina o contra otras personas.

> 🚧 **En desarrollo.** Este README describe cómo será el proyecto terminado. El avance está en [`todo.md`](todo.md): lo que no esté marcado allí puede no funcionar todavía.

## Los tres repos

| Repo | Qué hace |
|---|---|
| **sotacaballorey-backend** (este) | Reglas del juego, API, WebSocket y base de datos |
| [sotacaballorey-ia](https://github.com/sotacaballorey/sotacaballorey-ia) | Servicio interno que decide las jugadas de los bots |
| [sotacaballorey-frontend](https://github.com/sotacaballorey/sotacaballorey-frontend) | La web, en SvelteKit |

```
navegador ──> frontend
    │
    └── /api ──> backend ──> IA
                    │
                    └──> PostgreSQL
```

## Estructura

```
├── crates/
│   ├── game/             # reglas puras: sin web, base de datos ni async
│   └── server/           # Axum, WebSocket y sqlx
├── types/                # tipos de TypeScript generados: no los edites a mano
├── migrations/           # cambios de la base de datos
├── deploy/               # script que instala una versión en el servidor
├── docker-compose.yml    # levanta el proyecto completo
└── todo.md               # plan de trabajo
```

El detalle de cada archivo está en [`docs/architecture.md`](docs/architecture.md).

## Empezar

Necesitas [Rust](https://rustup.rs). Desde F3, la IA en marcha (sin ella, los bots juegan al azar); desde F5, Docker para PostgreSQL.

```bash
git clone https://github.com/sotacaballorey/sotacaballorey-backend
cd sotacaballorey-backend
cp .env.example .env
cargo run -p server
```

Comprueba que responde:

```bash
curl localhost:3000/api/health
```

## Configuración

| Variable | Para qué sirve | Ejemplo |
|---|---|---|
| `PORT` | Puerto del servidor | `3000` |
| `AI_URL` | Dirección del servicio de IA | `http://localhost:3001` |
| `RUST_LOG` | Nivel de detalle de los logs | `info` |
| `SWAGGER` | Activa la documentación interactiva (desde F3) | `true` |
| `SECURE_COOKIES` | Exige HTTPS para las cookies; `true` en producción (desde F3) | `false` |
| `ALLOWED_ORIGINS` | Webs que pueden conectarse (desde F4) | `http://localhost:5173` |
| `DATABASE_URL` | Conexión a PostgreSQL (desde F5) | `postgres://user:password@localhost/sotacaballorey` |

No subas nunca el archivo `.env`.

## Probar la API

Con `SWAGGER=true`, abre <http://localhost:3000/api/docs> para ver todas las rutas y lanzarlas desde el navegador. En producción va desactivado.

El WebSocket no aparece ahí, porque OpenAPI solo describe rutas HTTP.

## Comandos

| Comando | Qué hace |
|---|---|
| `cargo test --workspace` | Ejecuta los tests y, al hacerlo, regenera `types/` |
| `cargo test -p game` | Ejecuta solo los tests de las reglas |
| `cargo fmt` | Da formato al código |
| `cargo clippy --workspace -- -D warnings` | Busca errores habituales |
| `cargo doc -p game --open` | Abre la documentación de las reglas |
| `sqlx migrate run` | Aplica las migraciones (desde F5) |

## El juego en un minuto

- Cuatro jugadores, baraja de 40 y 10 cartas cada uno. Gana quien antes se queda sin cartas.
- De menor a mayor: 3, 4, 5, 6, 7, sota, caballo, rey y as.
- Se echa la misma cantidad de cartas que hay en la mesa, de valor igual o mayor, o se pasa.
- **El 2** es comodín: vale por cualquier carta.
- **El as** corta: limpia la mesa y vuelve a abrir quien lo ha echado.
- **Igualar** la mesa salta el turno del siguiente.

Las reglas completas están en la fase F1 de [`todo.md`](todo.md).

## Principios

- **El servidor manda.** El navegador propone una jugada y el servidor decide si vale.
- **Nadie recibe cartas ajenas.** Cada jugador, y también el bot, ve solo su `PlayerView`.
- **`game` no conoce el exterior.** Ni web, ni base de datos, ni reloj. El azar entra siempre como semilla.
- **La semilla es secreta** mientras dura la partida: quien la tenga conoce todas las cartas.

## Publicar una versión

La IA y el frontend dependen de los tags de este repo. Si cambias las reglas o la API:

1. Comprueba que los tests pasan y que `types/` está actualizado en Git.
2. Crea y sube el tag:

   ```bash
   git tag v0.2.0
   git push origin v0.2.0
   ```

3. Actualiza el tag en `sotacaballorey-ia` y en `sotacaballorey-frontend`.

## Licencia

[MIT](LICENSE).
