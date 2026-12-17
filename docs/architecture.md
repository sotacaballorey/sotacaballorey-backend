# Arquitectura del backend

Cómo se organiza el código cuando el proyecto esté completo. Cada archivo se crea al llegar a su tarea en [`todo.md`](../todo.md), no antes.

Las firmas son orientativas: marcan la forma, no la solución.

## Carpetas

```
├── .cargo/config.toml    # carpeta de salida de ts-rs
├── .github/workflows/    # ci, release y audit
├── Cargo.toml            # workspace
├── Cargo.lock
├── rust-toolchain.toml
├── Dockerfile
├── docker-compose.yml    # desarrollo
├── .env.example
├── crates/
│   ├── game/
│   │   ├── src/
│   │   │   ├── lib.rs
│   │   │   ├── card.rs
│   │   │   ├── deck.rs
│   │   │   ├── moves.rs
│   │   │   ├── round/
│   │   │   │   ├── mod.rs
│   │   │   │   ├── validate.rs
│   │   │   │   ├── apply.rs
│   │   │   │   └── legal_moves.rs
│   │   │   ├── exchange.rs
│   │   │   ├── game.rs
│   │   │   ├── event.rs
│   │   │   └── view.rs
│   │   └── tests/
│   │       └── random_games.rs
│   └── server/
│       ├── src/
│       │   ├── main.rs
│       │   ├── lib.rs
│       │   ├── config.rs
│       │   ├── state.rs
│       │   ├── error.rs
│       │   ├── ai.rs
│       │   ├── routes/
│       │   │   ├── games.rs
│       │   │   ├── rooms.rs
│       │   │   ├── accounts.rs
│       │   │   └── ws.rs
│       │   ├── live_game/
│       │   │   ├── task.rs
│       │   │   ├── messages.rs
│       │   │   └── bots.rs
│       │   ├── auth/
│       │   │   ├── guest.rs
│       │   │   ├── user.rs
│       │   │   └── password.rs
│       │   └── db/
│       │       ├── users.rs
│       │       ├── sessions.rs
│       │       └── games.rs
│       └── tests/
├── migrations/
├── .sqlx/                # consultas comprobadas, generado
├── types/                # TypeScript, generado
└── deploy/
    ├── deploy.sh
    ├── docker-compose.yml    # producción
    └── Caddyfile
```

Los tests pequeños van al final de cada archivo. En `tests/` van los que juegan partidas enteras o prueban la API completa.

## `game`: las reglas

| Archivo | Contiene |
|---|---|
| `lib.rs` | Qué es público |
| `card.rs` | `Suit`, `CardValue`, `Rank`, `Card`, `is_wild()` |
| `deck.rs` | `full_deck()`, `shuffled(seed)`, `deal()` |
| `moves.rs` | `Seat`, `Move`, `Table`, `MoveError` |
| `round/mod.rs` | `RoundState`, crear la ronda, quién abre |
| `round/validate.rs` | Turno, cartas, comodines, mesa y paso |
| `round/apply.rs` | Turnos, cortes, saltos y puestos |
| `round/legal_moves.rs` | Lista de jugadas posibles |
| `exchange.rs` | Mejores cartas, entregar y devolver |
| `game.rs` | `Game`, `Phase`, rondas y puntos |
| `event.rs` | `GameEvent` y qué ve cada asiento |
| `view.rs` | `PlayerView` |

El resto del proyecto solo necesita esto:

```rust
pub enum Move {
    Play { cards: Vec<Card>, rank: Rank },
    Pass,
}

impl Game {
    pub fn new(seed: u64, rounds: u8) -> Self;
    pub fn play(&mut self, seat: Seat, mv: Move) -> Result<Vec<GameEvent>, MoveError>;
    pub fn exchange(&mut self, seat: Seat, cards: Vec<Card>) -> Result<Vec<GameEvent>, MoveError>;
    pub fn view(&self, seat: Seat) -> PlayerView;
}
```

Se usa `mv` porque `move` es una palabra reservada en Rust.

## `server`: web y base de datos

| Archivo | Contiene |
|---|---|
| `main.rs` | Lee la configuración, activa los logs y arranca |
| `lib.rs` | `create_app(state) -> Router`, que usan también los tests |
| `config.rs` | `Config`, leída de variables de entorno |
| `state.rs` | Partidas activas, salas, cliente de IA y base de datos |
| `error.rs` | `ApiError` y su código HTTP |
| `ai.rs` | `AiClient`: tiempo límite, jugada de reserva y pausa tras fallos |
| `routes/games.rs` | Crear, ver, jugar, intercambiar y repetición |
| `routes/rooms.rs` | Crear, unirse, salir y empezar |
| `routes/accounts.rs` | Registro, login, perfil, historial y contraseña |
| `routes/ws.rs` | Abre el WebSocket y comprueba el `Origin` |
| `live_game/task.rs` | Bucle que recibe órdenes y avisa a los jugadores |
| `live_game/messages.rs` | `ClientMessage` y `ServerMessage` |
| `live_game/bots.rs` | Juega por los bots y los desconectados |
| `auth/` | Invitados, usuarios y contraseñas |
| `db/` | Consultas con `sqlx` |

## Quién puede usar a quién

- `game` no depende de `server` ni de ningún otro módulo del proyecto.
- `routes/` usa `live_game/`, `auth/` y `db/`, nunca al revés.
- Solo `db/` escribe SQL y solo `ai.rs` habla con la IA.

## El viaje de una jugada (F3)

1. La web envía la jugada a `POST /api/games/{id}/moves`.
2. `routes/games.rs` comprueba quién eres y llama a `Game::play`.
3. `validate.rs` la acepta y `apply.rs` cambia el estado.
4. `bots.rs` pide las siguientes jugadas a la IA, hasta que le toque a una persona.
5. La respuesta lleva los eventos en orden y la nueva `PlayerView`.

Desde F4 las órdenes llegan por WebSocket a `live_game/task.rs`, que es la única dueña de la partida.

## Glosario

El código está en inglés y la documentación en español. Usa siempre estos nombres en los tres repos:

| Español | Código |
|---|---|
| Palo: oros, copas, espadas, bastos | `Suit`: `Coins`, `Cups`, `Swords`, `Clubs` |
| Valor impreso en la carta | `CardValue` |
| Sota, caballo, rey, as | `Jack`, `Knight`, `King`, `Ace` |
| Rango o fuerza de una jugada | `Rank` |
| Comodín (el 2) | `wild` |
| Asiento | `Seat` |
| Echar, pasar | `Play`, `Pass` |
| Mesa | `Table` |
| Cortar | `cut` |
| Saltar turno | `skip` |
| Ronda, partida, sala | `Round`, `Game`, `Room` |
| Intercambio | `exchange` |
| Presidente, vicepresidente | `President`, `VicePresident` |
| Viceculo, culo | `ViceScum`, `Scum` |
