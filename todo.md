# Sotacaballorey

El presidente (o culo) online, contra la máquina o contra otras personas.

**Stack:** Rust + Axum · SvelteKit + TypeScript · PostgreSQL + sqlx · Docker + GitHub Actions

## Cómo usar este archivo

- Haz las tareas **de arriba abajo**. El número indica el orden: `F1.03` es la tercera tarea de la fase 1.
- La palabra en negrita es el área: Backend, Frontend, IA, BD o DevOps. `DevOps/ia` indica el repo; sin nada, es el del backend.
- Una tarea está terminada cuando se cumple su **Hecho cuando**, con sus tests incluidos.
- No pases de fase hasta cumplir su "Terminada cuando".

| Fase | Objetivo | Terminada cuando... |
|---|---|---|
| F0 | Preparar los proyectos y el CI/CD | El CI está en verde y un tag publica la imagen en los tres repos |
| F1 | Presidente en Rust puro | Se juegan 1.000 partidas completas en los tests |
| F2 | Bot sencillo | Cuatro bots juegan 1.000 partidas sin errores |
| F3 | Web contra el bot | Juegas una partida entera desde el navegador |
| F4 | Online | Varias personas juegan desde dispositivos distintos, con bots en los huecos |
| F5 | Usuarios e historial | Las partidas sobreviven a un reinicio del servidor |
| F6 | Bot avanzado y ranking | El bot nuevo gana claramente al sencillo |

## Repositorios

```
sotacaballorey-backend/  # workspace de Cargo
├── crates/
│   ├── game/             # reglas puras: sin web, BD ni async
│   └── server/           # Axum, WebSocket, sqlx
├── types/                # tipos de TypeScript generados con ts-rs
├── migrations/
├── docker-compose.yml    # levanta los tres servicios
└── todo.md

sotacaballorey-ia/  # servicio Axum interno con los bots
└── src/

sotacaballorey-frontend/  # SvelteKit
└── src/
```

**Cómo se conectan**

- `sotacaballorey-ia` usa el crate `game` como dependencia Git, fijada a un tag de `sotacaballorey-backend`.
- `server` pide las jugadas a `sotacaballorey-ia` por HTTP. Nunca importa su código: así no hay dependencia circular.
- `sotacaballorey-frontend` copia los tipos de `types/` desde un tag de `sotacaballorey-backend`.
- Si cambia `game` o la API: nuevo tag en el backend y después actualizar IA y frontend. Hazlo siempre que una tarea de IA o frontend necesite tipos o reglas nuevas, aunque no haya una tarea que lo diga.

## Decisiones de diseño

- **Código en inglés:** nombres, archivos, rutas, tablas, variables, comentarios y mensajes de log. La documentación y los textos de la web, en español. El glosario está en `docs/architecture.md`.
- El servidor manda: el cliente propone una jugada y el servidor la valida.
- Cada jugador recibe solo su `PlayerView`, nunca el estado completo. Los eventos tampoco muestran cartas privadas.
- El bot usa esa misma `PlayerView`, así que no puede hacer trampas.
- `game` no conoce Axum ni la base de datos.
- El servidor valida también las jugadas de la IA. Si esta no responde a tiempo, hace una jugada válida al azar.
- `sotacaballorey-ia` no guarda estado ni es accesible desde internet.
- El azar entra desde fuera (semilla o generador), para poder repetir partidas en los tests.

---

## F0 · Preparar los proyectos y el CI/CD

**Terminada cuando:** el CI está en verde y un tag publica la imagen en los tres repos.

Los archivos de CI/CD ya están hechos: solo hay que copiarlos y comprobarlos.

- [ ] `F0.01` **DevOps** · Crear la organización y los tres repos
  - Crea la organización en GitHub y dentro `sotacaballorey-backend`, `sotacaballorey-ia` y `sotacaballorey-frontend`, con los issues activados.
  - **Hecho cuando:** los tres repos existen y puedes clonarlos.

- [ ] `F0.02` **DevOps** · Añadir `.gitignore`, README y licencia MIT a cada repo
  - Cópialos del paquete de CI/CD. En el frontend, créalos después del proyecto SvelteKit, porque este genera los suyos. Copia también `todo.md` al backend. Cada repo trae también su `docs/architecture.md`.
  - **Hecho cuando:** los tres repos tienen su primer commit en `main`.

- [ ] `F0.03` **Backend** · Instalar las herramientas de Rust
  - Instala Rust con `rustup`, los componentes `clippy` y `rustfmt`, y la extensión `rust-analyzer` en tu editor.
  - **Hecho cuando:** `cargo --version` y `cargo clippy --version` responden.

- [ ] `F0.04` **Backend** · Crear el workspace de Cargo
  - En `sotacaballorey-backend`, crea un `Cargo.toml` raíz con `[workspace]`, el crate de librería `crates/game` y el binario `crates/server`, que depende de `game` por ruta.
  - **Hecho cuando:** `cargo build` compila los dos crates desde la raíz.

- [ ] `F0.05` **Backend** · Fijar la versión de Rust y los avisos
  - Añade `rust-toolchain.toml` con la versión estable que uses y activa `clippy::all` en `[workspace.lints]`, heredado por los dos crates.
  - **Hecho cuando:** `cargo clippy --workspace -- -D warnings` pasa sin avisos.

- [ ] `F0.06` **DevOps** · CI del backend
  - Copia `.github/workflows/ci.yml`: formato, `clippy`, tests y comprobación de `types/`. Sube también `Cargo.lock`.
  - **Hecho cuando:** sale en verde, y en rojo si rompes un test a propósito.

- [ ] `F0.07` **DevOps** · Dockerfile del backend
  - Copia `Dockerfile` y `.dockerignore`. Compila en una imagen de Rust y deja solo el binario, con un usuario sin privilegios.
  - **Hecho cuando:** `docker build .` termina y la imagen ejecuta `server`, aunque de momento solo salude.

- [ ] `F0.08` **IA** · Crear el proyecto `sotacaballorey-ia`
  - Crea un paquete con `src/lib.rs` para los bots y `src/bin/server.rs`, que de momento solo salude. Añade `game` como dependencia Git apuntando al repo del backend.
  - **Hecho cuando:** `cargo test` compila usando `game` desde GitHub.

- [ ] `F0.09` **IA** · Usar tu copia local de `game` mientras desarrollas
  - Añade una sección `[patch]` en `.cargo/config.toml` que apunte a `../sotacaballorey-backend/crates/game`. Ignora ese archivo en Git y explica el truco en el README.
  - **Hecho cuando:** un cambio en tu `game` local se nota en la IA sin hacer push.

- [ ] `F0.10` **DevOps/ia** · CI de la IA
  - Copia el workflow. Si el repo del backend es privado, añade una clave de lectura para descargar `game`.
  - **Hecho cuando:** sale en verde.

- [ ] `F0.11` **DevOps/ia** · Dockerfile de la IA
  - Copia `Dockerfile` y `.dockerignore`. Compila el binario `server`.
  - **Hecho cuando:** `docker build .` termina y la imagen arranca.

- [ ] `F0.12` **Frontend** · Crear el proyecto SvelteKit
  - Usa `npx sv create` con TypeScript, ESLint, Prettier, Vitest y el adaptador de Node. Sube `package-lock.json`.
  - **Hecho cuando:** `npm run dev` muestra la página inicial.

- [ ] `F0.13` **DevOps/frontend** · CI del frontend
  - Copia el workflow: lint, tipos, tests y build.
  - **Hecho cuando:** sale en verde.

- [ ] `F0.14` **DevOps/frontend** · Dockerfile del frontend
  - Copia `Dockerfile` y `.dockerignore`. Compila la web y la sirve con Node y un usuario sin privilegios.
  - **Hecho cuando:** la imagen sirve la página inicial en el puerto 3000.

- [ ] `F0.15` **DevOps** · Publicar imágenes al crear un tag
  - Copia `release.yml` a los tres repos y sube un tag `v0.0.1` en cada uno. Pasa el CI, construye la imagen y la sube al registro de GitHub. Comprueba la visibilidad de cada imagen: si queda privada, el servidor necesitará iniciar sesión para descargarla.
  - **Hecho cuando:** las tres imágenes aparecen en la organización.

- [ ] `F0.16` **DevOps** · Dejar el despliegue preparado y apagado
  - `release.yml` ya incluye el despliegue, pero solo se ejecuta si la variable `DEPLOY_ENABLED` vale `true`. No la crees todavía.
  - **Hecho cuando:** con el tag `v0.0.1`, el paso de despliegue aparece como omitido.

- [ ] `F0.17` **DevOps** · Vigilar las dependencias
  - Copia `dependabot.yml` y `audit.yml` a los tres repos.
  - **Hecho cuando:** la auditoría, lanzada a mano, termina en los tres.

- [ ] `F0.18` **DevOps** · Proteger `main`
  - En cada repo, exige que el CI esté en verde antes de fusionar. En el plan gratuito de GitHub, esto requiere que el repo sea público.
  - **Hecho cuando:** GitHub no deja fusionar una PR con el CI en rojo.

---

## F1 · Presidente en Rust puro

**Terminada cuando:** se juegan 1.000 partidas completas en los tests.

### Reglas del presidente

Así se juega en Sotacaballorey. Los tests de esta fase salen de aquí.

- 4 jugadores, baraja española de 40 cartas, 10 por jugador.
- Orden, de menor a mayor: 3, 4, 5, 6, 7, sota, caballo, rey, as. El palo no importa.
- Quien abre saca una o más cartas del mismo valor. Los demás echan la misma cantidad, de valor **igual o mayor**, o pasan.
- **El 2 es comodín:** vale por cualquier carta, también por un as. Se juega solo o acompañando a otras, y quien lo echa dice qué valor representa.
- **El as corta:** se limpia la mesa y vuelve a abrir quien lo ha echado. Hay que echar tantos ases como cartas pida la mesa.
- **Igualar salta turno:** si echas el mismo valor que hay en la mesa, el siguiente jugador pierde ese turno, pero sigue en juego. Ejemplo: hay un 4, echas otro 4 y el siguiente no juega.
- Si al saltar el turno vuelve a quien ha igualado, porque solo quedaban dos en juego, se limpia la mesa y abre él.
- Quien pasa no vuelve a jugar hasta que se limpie la mesa.
- Cuando todos los demás han pasado, se limpia la mesa y abre el último que echó cartas.
- Si a quien le toca abrir ya no le quedan cartas, abre el siguiente jugador activo.
- Se puede terminar con cualquier carta, también con un 2 o un as.
- En la primera ronda abre quien tenga el 3 de oros; en las demás, el culo.
- El orden en que os quedáis sin cartas decide los puestos: presidente, vicepresidente, viceculo y culo.
- Desde la segunda ronda, el culo da sus 2 mejores cartas al presidente y recibe 2 que este elige después de verlas. Vicepresidente y viceculo hacen lo mismo con 1. Las mejores son los doses, luego los ases y después el resto por orden.
- Una partida dura 5 rondas. Cada una da 3 puntos al presidente, 2 al vicepresidente, 1 al viceculo y 0 al culo.

### Tareas

- [ ] `F1.01` **Backend** · Definir `Suit`
  - `enum` con `Coins`, `Cups`, `Swords` y `Clubs`. Deriva `Debug`, `Clone`, `Copy`, `PartialEq`, `Eq` y `Hash`.
  - **Hecho cuando:** compila y hay una constante con los cuatro palos.

- [ ] `F1.02` **Backend** · Definir `CardValue`
  - `enum` con los diez valores de la baraja: as, 2 a 7, sota, caballo y rey. Es lo que está impreso en la carta, no su fuerza.
  - **Hecho cuando:** compila y hay una constante con los diez valores.

- [ ] `F1.03` **Backend** · Definir `Rank`, la fuerza de una jugada
  - `enum` ordenado de 3 a as, **sin el 2**, porque el 2 siempre representa a otro. Deriva `PartialOrd` y `Ord`: el orden de declaración es el orden de fuerza.
  - **Hecho cuando:** un test comprueba que el 3 es el menor, el as el mayor y el rey va justo antes del as.

- [ ] `F1.04` **Backend** · Convertir `CardValue` en `Rank`
  - Función `rank()` que devuelve `Option<Rank>`: `None` para el 2 y `Some` para el resto.
  - **Hecho cuando:** un test cubre el 2, el 3 y el as.

- [ ] `F1.05` **Backend** · Definir `Card`
  - `struct` con `suit` y `value`, que se pueda copiar, comparar y usar en un `HashSet`. Añade `is_wild()`.
  - **Hecho cuando:** un test comprueba que solo los doses son comodín.

- [ ] `F1.06` **Backend** · Crear la baraja completa
  - Función que devuelve las 40 cartas combinando palos y valores.
  - **Hecho cuando:** un test comprueba que hay 40 cartas, todas distintas, y 4 comodines.

- [ ] `F1.07` **Backend** · Barajar con semilla
  - Función que recibe una semilla `u64` y baraja con un generador reproducible, por ejemplo `ChaCha8Rng` de `rand_chacha`.
  - **Hecho cuando:** la misma semilla da siempre el mismo orden y dos semillas distintas dan órdenes distintos.

- [ ] `F1.08` **Backend** · Definir `Seat`
  - Tipo propio para identificar a los jugadores del 0 al 3, en vez de un número suelto. Añade un método que dé el asiento siguiente, volviendo del 3 al 0.
  - **Hecho cuando:** un test recorre los cuatro asientos y vuelve al primero.

- [ ] `F1.09` **Backend** · Repartir las cartas
  - Función que reparte la baraja barajada en cuatro manos de 10.
  - **Hecho cuando:** un test comprueba que cada mano tiene 10 cartas y que juntas forman la baraja.

- [ ] `F1.10` **Backend** · Definir `Move`
  - `enum` con `Play { cards, rank }` y `Pass`. `rank` es el valor que representan las cartas, necesario por los comodines.
  - **Hecho cuando:** puedes construir en un test "un 4 y un 2 como pareja de cuatros".

- [ ] `F1.11` **Backend** · Definir `Table`
  - `struct` con lo último que se ha echado: `rank`, cantidad, cartas y quién lo echó. La mesa limpia se representa con `Option<Table>` a `None`.
  - **Hecho cuando:** compila y está documentado con un comentario.

- [ ] `F1.12` **Backend** · Definir `RoundState`
  - `struct` con las cuatro manos, el turno, la mesa, quién ha pasado, el orden en que van terminando y las cartas ya jugadas.
  - **Hecho cuando:** compila y todos los campos son privados, con métodos para leerlos.

- [ ] `F1.13` **Backend** · Crear una ronda nueva
  - Constructor que recibe las manos y quién abre. Añade una función que busque quién tiene el 3 de oros, para la primera ronda.
  - **Hecho cuando:** un test comprueba que en la primera ronda abre quien tiene el 3 de oros.

- [ ] `F1.14` **Backend** · Definir `MoveError`
  - `enum` con un caso por motivo: no es tu turno, no tienes esa carta, combinación no válida, cantidad distinta, rango menor, no puedes pasar al abrir y ronda terminada. Usa `thiserror`.
  - **Hecho cuando:** cada caso tiene un código estable y un mensaje claro en inglés. La web muestra su propio texto en español según el código.

- [ ] `F1.15` **Backend** · Validar el turno
  - Primera comprobación de `validate(seat, mv)`: la ronda sigue en marcha y le toca a ese asiento.
  - **Hecho cuando:** hay tests de jugar fuera de turno y con la ronda terminada.

- [ ] `F1.16` **Backend** · Validar que tienes las cartas
  - Todas las cartas de la jugada están en tu mano y ninguna aparece repetida.
  - **Hecho cuando:** hay tests con una carta ajena y con la misma carta dos veces.

- [ ] `F1.17` **Backend** · Validar la combinación y los comodines
  - La jugada tiene al menos una carta, y cada una es un 2 o coincide con el `rank` indicado. Vale echar solo doses.
  - **Hecho cuando:** hay tests de 4+4, 4+2, 2 solo, 4+5 (rechazada) y jugada vacía (rechazada).

- [ ] `F1.18` **Backend** · Validar contra la mesa
  - Si hay mesa, la cantidad debe ser la misma y el rango igual o mayor. Si está limpia, vale cualquier combinación.
  - **Hecho cuando:** hay tests de rango mayor, igual, menor y cantidad distinta.

- [ ] `F1.19` **Backend** · Validar el paso
  - No se puede pasar con la mesa limpia, porque te toca abrir.
  - **Hecho cuando:** hay un test de pasar al abrir (rechazado) y otro con mesa (aceptado).

- [ ] `F1.20` **Backend** · Definir `GameEvent`
  - `enum` con lo que ocurre al jugar: cartas echadas, jugador pasa, turno saltado, mesa limpia (y por qué), jugador termina con su puesto y ronda terminada. La web lo usará para animar.
  - **Hecho cuando:** compila y cada evento lleva los datos necesarios para contarlo.

- [ ] `F1.21` **Backend** · Implementar `apply_move` para echar cartas
  - Valida, quita las cartas de la mano, actualiza la mesa y devuelve `Result<Vec<GameEvent>, MoveError>`. Si hay error, el estado no cambia.
  - **Hecho cuando:** hay un test de jugada válida y otro que compara el estado antes y después de un error.

- [ ] `F1.22` **Backend** · Pasar el turno al siguiente
  - Tras una jugada, busca el siguiente asiento que tenga cartas y no haya pasado.
  - **Hecho cuando:** hay tests saltando a uno que ha pasado y a uno que ya ha terminado.

- [ ] `F1.23` **Backend** · Implementar `Pass`
  - Marca al jugador como pasado: no vuelve a jugar hasta que se limpie la mesa.
  - **Hecho cuando:** un test comprueba que no le vuelve a tocar en esa mesa.

- [ ] `F1.24` **Backend** · Limpiar la mesa cuando todos han pasado
  - hay tests de quién abre, de que todos pueden volver a jugar y de que el último no pierde su turno.
  - **Hecho cuando:** un test comprueba quién abre y que todos pueden volver a jugar.

- [ ] `F1.25` **Backend** · Decidir quién abre si ya no tiene cartas
  - Si a quien le toca abrir ha terminado, abre el siguiente asiento con cartas.
  - **Hecho cuando:** un test: alguien echa su última carta, los demás pasan y abre el siguiente.

- [ ] `F1.26` **Backend** · Corte con ases
  - Si el rango es as, la mesa se limpia al momento y abre quien ha cortado. La cantidad debe coincidir: una pareja se corta con dos ases, o con un as y un 2.
  - **Hecho cuando:** hay tests de corte con un as, con un 2 que vale por as y con as+2 sobre una pareja.

- [ ] `F1.27` **Backend** · Corte con las últimas cartas
  - Si cortas y te quedas sin cartas, terminas y abre el siguiente jugador activo.
  - **Hecho cuando:** un test comprueba el puesto y quién abre.

- [ ] `F1.28` **Backend** · Saltar turno al igualar
  - Si el rango es igual al de la mesa, el siguiente jugador en juego pierde ese turno. No cuenta como pasado.
  - **Hecho cuando:** un test: sobre un 4 echas otro 4, el siguiente no juega y más tarde sí puede.

- [ ] `F1.29` **Backend** · Igualar cuando solo quedan dos en juego
  - Si al saltar el turno no queda nadie más antes de volver a quien ha igualado, se limpia la mesa y abre él.
  - **Hecho cuando:** hay un test normal y otro en el que iguala con su última carta.

- [ ] `F1.30` **Backend** · Asignar los puestos
  - Guarda el orden en que terminan. Cuando solo queda uno con cartas, es el culo y acaba la ronda.
  - **Hecho cuando:** un test lleva una ronda casi terminada al final y comprueba los cuatro puestos.

- [ ] `F1.31` **Backend** · Calcular las jugadas válidas sin comodines
  - Función que lista las jugadas posibles de un asiento usando solo cartas naturales, más `Pass` si se puede. No repitas la misma jugada cambiando solo los palos.
  - **Hecho cuando:** un test con una mano conocida da la lista esperada, con mesa y sin ella.

- [ ] `F1.32` **Backend** · Añadir los comodines a las jugadas válidas
  - Incluye combinaciones de naturales con doses y de solo doses, para cada rango posible.
  - **Hecho cuando:** con una mano de 4, 4 y 2 sobre una pareja aparecen 4+4 y 4+2, y toda jugada listada pasa `validate`.

- [ ] `F1.33` **Backend** · Definir `PlayerView`
  - `struct` con lo que un jugador puede saber: su mano, la mesa, el turno, cuántas cartas tiene cada rival, quién ha pasado, los puestos, las cartas ya jugadas y sus jugadas válidas.
  - **Hecho cuando:** compila y hay un método que la genera para un asiento.

- [ ] `F1.34` **Backend** · Comprobar que la vista no filtra nada
  - Test de seguridad: la vista no debe contener cartas que sigan en manos rivales.
  - **Hecho cuando:** el test recorre los cuatro asientos y falla si añades a propósito una mano rival.

- [ ] `F1.35` **Backend** · Definir `Game`
  - `struct` con la ronda actual, el número de ronda, los puestos anteriores, los puntos y la fase: jugando, intercambio o terminada. El número de rondas es configurable, 5 por defecto.
  - **Hecho cuando:** se puede crear una partida a partir de una semilla.

- [ ] `F1.36` **Backend** · Sumar puntos por ronda
  - Al acabar cada ronda, suma 3 puntos al presidente, 2 al vicepresidente, 1 al viceculo y 0 al culo.
  - **Hecho cuando:** un test comprueba los puntos acumulados tras dos rondas.

- [ ] `F1.37` **Backend** · Repartir la ronda siguiente
  - Al acabar una ronda que no sea la última, reparte de nuevo con una semilla derivada de la inicial y pasa a la fase de intercambio.
  - **Hecho cuando:** la misma semilla inicial da la misma secuencia de repartos.

- [ ] `F1.38` **Backend** · Elegir las mejores cartas del culo y el viceculo
  - Función que devuelve las `n` mejores cartas de una mano: primero doses, luego ases y después por rango. Los empates se resuelven por palo.
  - **Hecho cuando:** hay tests con doses, con ases y con empate.

- [ ] `F1.39` **Backend** · Entregar las cartas forzosas
  - Al empezar el intercambio, el culo da 2 al presidente y el viceculo 1 al vicepresidente, sin elegir.
  - **Hecho cuando:** tras la entrega, presidente 12 cartas, vicepresidente 11, viceculo 9 y culo 8.

- [ ] `F1.40` **Backend** · Devolver las cartas elegidas
  - El presidente elige 2 cartas cualesquiera de su mano y el vicepresidente 1. Valida que las tienen y que la cantidad es correcta.
  - **Hecho cuando:** hay tests de elección correcta, carta ajena y cantidad equivocada.

- [ ] `F1.41` **Backend** · Empezar la ronda tras el intercambio
  - Cuando los dos han elegido, la fase pasa a jugando y abre el culo.
  - **Hecho cuando:** todos tienen 10 cartas y el turno es del culo.

- [ ] `F1.42` **Backend** · Terminar la partida
  - Tras la última ronda, la fase pasa a terminada y se calcula la clasificación. Con empate a puntos, gana quien quedó mejor en la última ronda.
  - **Hecho cuando:** hay un test normal y otro con empate.

- [ ] `F1.43` **Backend** · Completar `PlayerView` con datos de la partida
  - Añade la fase, el número de ronda, los puntos, la clasificación y, en el intercambio, qué cartas has dado y recibido y cuántas te toca elegir.
  - **Hecho cuando:** la web podría pintar cualquier pantalla usando solo la vista.

- [ ] `F1.44` **Backend** · Añadir eventos de partida y filtrar los privados
  - Eventos de intercambio, ronda nueva y partida terminada. Una función convierte cada evento en lo que puede ver cada asiento: las cartas intercambiadas solo las ven quien las da y quien las recibe.
  - **Hecho cuando:** un test comprueba que los otros dos jugadores saben que hubo intercambio, pero no qué cartas.

- [ ] `F1.45` **Backend** · Test de partidas completas al azar
  - Juega 1.000 partidas con semillas distintas eligiendo jugadas válidas al azar. Tras cada jugada comprueba que siguen existiendo 40 cartas, sin duplicados.
  - **Hecho cuando:** todas terminan, sin pánicos y con un límite de turnos que detecte bucles infinitos.

- [ ] `F1.46` **Backend** · Añadir `serde` a los tipos públicos
  - Deriva `Serialize` y `Deserialize` en `Card`, `Rank`, `Move`, `GameEvent` y `PlayerView`. `RoundState` no, para no enviarlo por error.
  - **Hecho cuando:** un test convierte una vista a JSON y de vuelta sin perder nada.

- [ ] `F1.47` **Backend** · Documentar `game`
  - Comentarios `///` en los tipos y funciones públicas, con un ejemplo de uso en la portada del crate.
  - **Hecho cuando:** `cargo doc` no da avisos y el ejemplo pasa como test.

- [ ] `F1.48` **DevOps** · Publicar `v0.1.0`
  - Crea el tag en el backend y cambia la dependencia de la IA para que use `tag = "v0.1.0"`.
  - **Hecho cuando:** la IA compila contra el tag, sin el `[patch]` local.

---

## F2 · Bot sencillo

**Terminada cuando:** cuatro bots juegan 1.000 partidas sin errores.

- [ ] `F2.01` **IA** · Definir `trait Bot`
  - Dos métodos: elegir jugada y elegir las cartas del intercambio. Ambos reciben solo una `PlayerView`.
  - **Hecho cuando:** compila y `game` no necesita cambios.

- [ ] `F2.02` **IA** · `RandomBot`: elegir jugada
  - Escoge al azar entre las jugadas válidas de la vista. Recibe el generador desde fuera.
  - **Hecho cuando:** un test comprueba que siempre devuelve una jugada de la lista.

- [ ] `F2.03` **IA** · `RandomBot`: elegir intercambio
  - Devuelve la cantidad pedida de cartas de su mano, al azar y sin repetir.
  - **Hecho cuando:** un test lo prueba con 1 y con 2 cartas.

- [ ] `F2.04` **IA** · Simular una partida entre cuatro bots
  - Función que recibe cuatro bots y una semilla, juega la partida entera y devuelve la clasificación.
  - **Hecho cuando:** la misma semilla da el mismo resultado.

- [ ] `F2.05` **IA** · Simulador por línea de comandos
  - Binario `simulator` que juega N partidas y muestra, para cada bot, su puesto medio y sus victorias.
  - **Hecho cuando:** `cargo run --release --bin simulator -- 1000` termina sin errores.

- [ ] `F2.06` **IA** · Rotar los asientos en el simulador
  - Cambia de sitio a los bots en cada partida para que la posición no favorezca a ninguno.
  - **Hecho cuando:** cuatro bots aleatorios obtienen puestos medios parecidos.

- [ ] `F2.07` **IA** · `RuleBot`: abrir la mesa
  - Abre con su rango más bajo y echa todas las cartas naturales que tenga de él.
  - **Hecho cuando:** un test con una mano conocida da la jugada esperada.

- [ ] `F2.08` **IA** · `RuleBot`: responder con lo mínimo
  - Sobre una mesa, echa la jugada válida de rango más bajo sin usar comodines. Si no hay ninguna, sigue con las demás reglas.
  - **Hecho cuando:** un test comprueba que no gasta un rey si tiene una sota que sirve.

- [ ] `F2.09` **IA** · `RuleBot`: no romper grupos
  - Entre jugadas posibles, evita separar parejas y tríos salvo que sea la única opción sin comodines.
  - **Hecho cuando:** un test con 5, 6 y 6 sobre un 4 elige el 5.

- [ ] `F2.10` **IA** · `RuleBot`: guardar doses y ases
  - Solo los usa si le quedan pocas cartas, por ejemplo 4, o si un rival está a punto de terminar. En otro caso, pasa.
  - **Hecho cuando:** hay tests de ambas situaciones.

- [ ] `F2.11` **IA** · `RuleBot`: igualar para saltar al rival
  - Prefiere igualar la mesa cuando al siguiente jugador le quedan 1 o 2 cartas.
  - **Hecho cuando:** un test comprueba que iguala en ese caso.

- [ ] `F2.12` **IA** · `RuleBot`: terminar si puede
  - Si una jugada válida le deja sin cartas, la hace siempre.
  - **Hecho cuando:** un test con sus últimas dos cartas lo comprueba.

- [ ] `F2.13` **IA** · `RuleBot`: elegir intercambio
  - Devuelve sus cartas más bajas, evitando romper parejas si puede.
  - **Hecho cuando:** un test con una mano conocida.

- [ ] `F2.14` **IA** · Comparar los dos bots
  - Enfrenta a dos `RuleBot` contra dos `RandomBot` durante 1.000 partidas y apunta el resultado en el README.
  - **Hecho cuando:** `RuleBot` consigue mejor puesto medio.

---

## F3 · Web contra el bot

**Terminada cuando:** juegas una partida entera desde el navegador.

- [ ] `F3.01` **Backend** · Arrancar Axum con `GET /api/health`
  - Servidor con Tokio que escucha en un puerto y responde 200. Todas las rutas cuelgan de `/api`.
  - **Hecho cuando:** `curl localhost:3000/api/health` responde.

- [ ] `F3.02` **Backend** · Leer la configuración del entorno
  - `struct Config` con puerto, URL de la IA y si las cookies son seguras (`SECURE_COOKIES`), leída de variables de entorno. Añade `.env.example`.
  - **Hecho cuando:** si falta una variable, el servidor no arranca y dice cuál es.

- [ ] `F3.03` **Backend** · Añadir Swagger
  - Usa `utoipa`, `utoipa-axum` y `utoipa-swagger-ui`. Sirve la interfaz en `/api/docs` y el esquema en `/api/openapi.json`, solo si la variable `SWAGGER` vale `true`. Documenta ya `/api/health`.
  - **Hecho cuando:** puedes lanzar `/api/health` desde el navegador, y con `SWAGGER=false` la página da 404.

- [ ] `F3.04` **Backend** · Añadir logs
  - Configura `tracing` y `TraceLayer` de `tower-http`. El nivel se controla con `RUST_LOG`. No registres manos ni cookies.
  - **Hecho cuando:** cada petición deja ruta, código y duración.

- [ ] `F3.05` **IA** · Convertir la IA en servicio web
  - Binario con Axum, configuración por entorno y `GET /health`.
  - **Hecho cuando:** arranca en otro puerto a la vez que el backend.

- [ ] `F3.06` **IA** · `POST /move` en la IA
  - Recibe una `PlayerView` y devuelve la `Move` de `RuleBot`. Responde 422 si no es el turno de ese jugador.
  - **Hecho cuando:** un test de integración envía una vista y recibe una jugada válida.

- [ ] `F3.07` **IA** · `POST /exchange` en la IA
  - Recibe la vista y cuántas cartas hay que dar, y devuelve las elegidas.
  - **Hecho cuando:** un test de integración con 1 y con 2 cartas.

- [ ] `F3.08` **Backend** · Crear el cliente de la IA
  - `struct AiClient` con `reqwest` y un método por ruta. Tiempo límite de 2 segundos.
  - **Hecho cuando:** un test con un servidor simulado recibe la jugada.

- [ ] `F3.09` **Backend** · Jugada de reserva si la IA falla
  - hay tests de tiempo agotado, error 500, jugada ilegal y pausa tras varios fallos.
  - **Hecho cuando:** hay tests de tiempo agotado, error 500 y jugada ilegal.

- [ ] `F3.10` **Backend** · Guardar las partidas en memoria
  - Estado de la aplicación con un mapa de identificador (`Uuid`) a partida. Bloquea cada partida por separado y no mantengas un bloqueo de `std` durante un `.await`.
  - **Hecho cuando:** dos peticiones a partidas distintas no se esperan.

- [ ] `F3.11` **Backend** · Identificar al invitado
  - Si no hay cookie, crea una con un identificador aleatorio: `HttpOnly`, `SameSite=Lax` y `Secure` en producción. Haz un extractor que lo entregue a las rutas. Ese identificador funciona como una contraseña: no lo envíes nunca a otros jugadores ni a los logs.
  - **Hecho cuando:** la segunda petición reconoce al mismo invitado.

- [ ] `F3.12` **Backend** · Definir los errores de la API
  - `enum ApiError` con `IntoResponse`. Devuelve JSON con código y mensaje: 400 si los datos están mal formados, 403 si no es tu partida, 404 si no existe, 409 si no es tu turno y 422 si la jugada no vale.
  - **Hecho cuando:** un test comprueba código HTTP y cuerpo de cada caso.

- [ ] `F3.13` **Backend** · Hacer jugar a los bots
  - Función que, mientras le toque a un bot, pide su jugada, la aplica y acumula los eventos. También resuelve sus intercambios.
  - **Hecho cuando:** un test comprueba que se detiene al llegar el turno humano o el final.

- [ ] `F3.14` **Backend** · `POST /api/games`
  - Crea una partida con el invitado en el asiento 0 y tres bots. Si abre un bot, ya juega. Genera la semilla con el azar seguro del sistema y pon nombre a los bots. La respuesta incluye asiento, nombre y tipo de cada jugador.
  - **Hecho cuando:** devuelve 201 con el identificador, la vista y los eventos.

- [ ] `F3.15` **Backend** · `GET /api/games/{id}`
  - Devuelve la vista del invitado en esa partida.
  - **Hecho cuando:** hay tests de 200, 403 y 404.

- [ ] `F3.16` **Backend** · `POST /api/games/{id}/moves`
  - Aplica tu jugada, hace jugar a los bots y devuelve los eventos en orden y la vista final.
  - **Hecho cuando:** hay tests de jugada válida, ilegal y fuera de turno.

- [ ] `F3.17` **Backend** · `POST /api/games/{id}/exchange`
  - Recibe las cartas que das como presidente o vicepresidente y arranca la ronda cuando todos han elegido.
  - **Hecho cuando:** hay tests de elección válida y de cantidad errónea.

- [ ] `F3.18` **Backend** · Documentar las rutas de la partida en Swagger
  - Anota cada ruta con `#[utoipa::path]`: qué recibe, qué devuelve, sus errores y un ejemplo. En `game`, deriva `ToSchema` detrás de una feature opcional `openapi`, para que las reglas no dependan de la web. Haz lo mismo con cada ruta nueva de las fases siguientes.
  - **Hecho cuando:** creas una partida y juegas una ronda entera solo desde Swagger.

- [ ] `F3.19` **Backend** · Test de una partida entera por HTTP
  - Test de integración que crea una partida y juega hasta el final escogiendo jugadas válidas de la vista.
  - **Hecho cuando:** termina con la clasificación de los cuatro jugadores.

- [ ] `F3.20` **Backend** · Test con la IA apagada
  - La misma partida, apuntando a una dirección donde no hay IA.
  - **Hecho cuando:** la partida termina igualmente.

- [ ] `F3.21` **Backend** · Generar los tipos de TypeScript
  - Deriva `TS` con `ts-rs` en todo lo que viaja por la API y expórtalo a `types/`. En `game`, ponlo detrás de una feature opcional, como con Swagger. Indica la carpeta con `TS_RS_EXPORT_DIR` en `.cargo/config.toml`.
  - **Hecho cuando:** los archivos `.ts` existen y están en Git.

- [ ] `F3.22` **DevOps** · Comprobar los tipos en CI
  - El CI ya falla si `types/` no está al día. Comprueba que los tests regeneran esa carpeta y que el workflow lo detecta.
  - **Hecho cuando:** cambiar un tipo sin regenerar pone el CI en rojo.

- [ ] `F3.23` **DevOps** · Publicar `v0.2.0`
  - Tag del backend con la API y los tipos. Actualiza la IA a esta versión si `game` ha cambiado.
  - **Hecho cuando:** el tag existe y la IA sigue en verde.

- [ ] `F3.24` **Frontend** · Script para copiar los tipos
  - `npm run types` descarga `types/` desde el tag del backend indicado en `package.json` a `src/lib/types`.
  - **Hecho cuando:** cambiar el tag y ejecutar el script actualiza los archivos.

- [ ] `F3.25` **Frontend** · Redirigir `/api` al backend en desarrollo
  - Configura el proxy de Vite. Así web y API comparten origen y no necesitas CORS.
  - **Hecho cuando:** `fetch('/api/health')` funciona desde el navegador.

- [ ] `F3.26` **Frontend** · Crear el cliente de la API
  - Un archivo con una función por ruta, usando los tipos generados. Convierte los errores del backend en un error propio con código y mensaje.
  - **Hecho cuando:** hay tests con `fetch` simulado para un éxito y un error.

- [ ] `F3.27` **Frontend** · Conseguir la baraja
  - 40 imágenes SVG y un reverso, con licencia que permita usarlas, o dibujadas por ti. Apunta autor y licencia en el README.
  - **Hecho cuando:** cada carta se encuentra por palo y valor.

- [ ] `F3.28` **Frontend** · Definir los estilos base
  - Variables CSS para colores, espacios, tipografía y tamaño de carta. Parte de una pantalla de 360 px de ancho.
  - **Hecho cuando:** los componentes usan las variables, sin valores sueltos.

- [ ] `F3.29` **Frontend** · Componente `Card`
  - Muestra una carta o el reverso. Estados: normal, seleccionada y no jugable. Es un botón con texto alternativo, por ejemplo "4 de copas".
  - **Hecho cuando:** una página de prueba enseña todos los estados.

- [ ] `F3.30` **Frontend** · Componente `Hand`
  - Muestra tus cartas ordenadas por rango, con los doses al final, y solapadas para que quepan 12 en un móvil.
  - **Hecho cuando:** se ven y se pueden tocar 12 cartas a 360 px.

- [ ] `F3.31` **Frontend** · Componente `Table`
  - Muestra las últimas cartas echadas, quién las echó y qué valor representan si hay comodines. Estado vacío cuando está limpia.
  - **Hecho cuando:** la página de prueba enseña ambos casos.

- [ ] `F3.32` **Frontend** · Componente `Opponent`
  - Nombre, número de cartas, si le toca, si ha pasado y su puesto cuando termina.
  - **Hecho cuando:** la página de prueba enseña los cuatro estados.

- [ ] `F3.33` **Frontend** · Página de inicio
  - Botón "Jugar contra la máquina" que crea la partida y lleva a `/game/[id]`.
  - **Hecho cuando:** pulsar el botón abre una partida nueva.

- [ ] `F3.34` **Frontend** · Página de partida
  - Carga la vista y coloca a los tres rivales, la mesa y tu mano. Pide los datos desde el navegador (`ssr = false`): el servidor de SvelteKit no tiene acceso a `/api`. Haz lo mismo en las demás páginas con datos del usuario.
  - **Hecho cuando:** al recargar, la partida sigue donde estaba.

- [ ] `F3.35` **Frontend** · Lógica de selección de cartas
  - Función pura que, con tu selección y las jugadas válidas, dice si puedes echar y con qué rangos. Ten en cuenta que cambiar de palo no cambia la jugada.
  - **Hecho cuando:** hay tests con naturales, comodines y selección no válida.

- [ ] `F3.36` **Frontend** · Seleccionar cartas en la mano
  - Tocar una carta la selecciona o la suelta. Las que no pueden formar ninguna jugada aparecen atenuadas.
  - **Hecho cuando:** solo puedes activar "Echar" con una jugada válida.

- [ ] `F3.37` **Frontend** · Botones "Echar" y "Pasar"
  - Envían la jugada y se desactivan mientras esperan respuesta. "Pasar" no aparece cuando te toca abrir.
  - **Hecho cuando:** no se puede enviar dos veces la misma jugada.

- [ ] `F3.38` **Frontend** · Elegir el valor del comodín
  - Si la selección admite varios rangos, por ejemplo un 2 solo, muestra un selector con los posibles. Si solo hay uno, no preguntes.
  - **Hecho cuando:** puedes echar un 2 como as y cortar.

- [ ] `F3.39` **Frontend** · Reproducir los eventos uno a uno
  - Tras cada respuesta, muestra las jugadas de los bots en orden, con una pausa de unos 700 ms entre ellas.
  - **Hecho cuando:** se entiende qué ha hecho cada bot.

- [ ] `F3.40` **Frontend** · Avisar de cortes y saltos
  - Mensaje breve en la mesa: "Corta", "Salta a Ana" o "Mesa limpia".
  - **Hecho cuando:** cada evento muestra su aviso.

- [ ] `F3.41` **Frontend** · Pantalla de intercambio
  - Enseña qué cartas has recibido o entregado y, si eres presidente o vicepresidente, te deja elegir cuáles das.
  - **Hecho cuando:** no puedes confirmar hasta tener la cantidad exacta.

- [ ] `F3.42` **Frontend** · Resultado de la ronda
  - Muestra los cuatro puestos y los puntos acumulados, con un botón para continuar.
  - **Hecho cuando:** aparece al terminar cada ronda.

- [ ] `F3.43` **Frontend** · Resultado de la partida
  - Clasificación final, con botones de revancha y de volver al inicio.
  - **Hecho cuando:** la revancha crea otra partida.

- [ ] `F3.44` **Frontend** · Estados de carga y error
  - Indicador mientras carga, mensaje comprensible si falla y botón de reintentar. Página propia para partida no encontrada.
  - **Hecho cuando:** con el backend apagado se ve el mensaje, no una pantalla en blanco.

- [ ] `F3.45` **Frontend** · Probar en un móvil real
  - Juega una partida entera en tu teléfono, en vertical, y corrige lo que no quepa o cueste tocar.
  - **Hecho cuando:** terminas la partida sin hacer zoom.

---

## F4 · Online

**Terminada cuando:** varias personas juegan desde dispositivos distintos, con bots en los huecos.

- [ ] `F4.01` **Backend** · Definir los mensajes del cliente
  - `enum ClientMessage`: jugar, intercambiar y pedir la vista. Con `serde` y `ts-rs`.
  - **Hecho cuando:** un test fija el JSON de cada mensaje.

- [ ] `F4.02` **Backend** · Definir los mensajes del servidor
  - `enum ServerMessage`: vista completa, eventos, error y cambios de jugadores. Cada uno lleva un número de versión de la partida.
  - **Hecho cuando:** un test fija el JSON de cada mensaje.

- [ ] `F4.03` **Backend** · Crear una tarea de Tokio por partida
  - La tarea es la única dueña de la partida y recibe órdenes por un canal `mpsc`. Sustituye al bloqueo por partida.
  - **Hecho cuando:** los tests de la API de F3 siguen pasando.

- [ ] `F4.04` **Backend** · Enviar a cada jugador su propia vista
  - La tarea guarda un canal de salida por asiento y, tras cada cambio, manda a cada uno los eventos y su vista.
  - **Hecho cuando:** un test comprueba que nadie recibe cartas ajenas.

- [ ] `F4.05` **Backend** · Abrir el WebSocket `/api/games/{id}/ws`
  - Comprueba la cookie antes de aceptar y conecta el socket con la tarea de la partida. Al entrar, envía la vista actual.
  - **Hecho cuando:** un cliente de prueba se conecta y recibe su vista.

- [ ] `F4.06` **Backend** · Comprobar el `Origin` del WebSocket
  - Rechaza conexiones desde dominios que no sean el tuyo, con la lista en la configuración.
  - **Hecho cuando:** un test con otro origen recibe 403.

- [ ] `F4.07` **Backend** · Limitar los mensajes del WebSocket
  - Tamaño máximo de 4 KB y 10 mensajes por segundo. Si se supera, cierra la conexión.
  - **Hecho cuando:** hay un test de cada límite.

- [ ] `F4.08` **Backend** · Detectar conexiones muertas
  - Envía un ping cada 20 segundos y cierra si no hay respuesta en 40.
  - **Hecho cuando:** un cliente que deja de responder aparece como desconectado.

- [ ] `F4.09` **Frontend** · Cliente WebSocket
  - Módulo que conecta, envía y recibe mensajes tipados, y guarda la última vista en el estado de la página. Activa `ws: true` en el proxy de Vite.
  - **Hecho cuando:** una partida contra bots funciona entera por WebSocket.

- [ ] `F4.10` **Frontend** · Reconectar automáticamente
  - Reintenta a 1, 2, 4 y hasta 10 segundos, y muestra "Reconectando...". Al volver, usa la vista nueva y descarta versiones antiguas.
  - **Hecho cuando:** quitas la wifi, la vuelves a poner y sigues jugando.

- [ ] `F4.11` **Backend** · Crear una sala
  - `POST /api/rooms` crea una sala con código corto difícil de adivinar. Quien la crea es el anfitrión.
  - **Hecho cuando:** devuelve el código y la sala aparece con un jugador.

- [ ] `F4.12` **Backend** · Unirse a una sala
  - `POST /api/rooms/{code}/join` ocupa el primer asiento libre con un nombre de 2 a 20 caracteres.
  - **Hecho cuando:** hay tests de sala llena, sala inexistente y unirse dos veces.

- [ ] `F4.13` **Backend** · Salir de una sala
  - Libera el asiento. Si sale el anfitrión, lo es el siguiente; si no queda nadie, se borra.
  - **Hecho cuando:** hay tests de los tres casos.

- [ ] `F4.14` **Backend** · Empezar la partida desde la sala
  - Solo el anfitrión. Los asientos vacíos los ocupan bots.
  - **Hecho cuando:** hay tests con 1, 2 y 4 personas, y de alguien que no es anfitrión.

- [ ] `F4.15` **Backend** · Volver a la sala al terminar
  - Al acabar la partida, la sala sigue abierta con los mismos jugadores y el anfitrión puede empezar otra.
  - **Hecho cuando:** un test juega dos partidas seguidas en la misma sala.

- [ ] `F4.16` **Backend** · Limitar la creación de partidas y salas
  - Máximo 10 por minuto y por IP, para que nadie llene la memoria del servidor. Obtén la IP del proxy solo si la petición viene de él.
  - **Hecho cuando:** la petición número 11 recibe 429.

- [ ] `F4.17` **Frontend** · Crear sala y compartir el enlace
  - Botón "Jugar con amigos", campo de nombre y botón para copiar o compartir el enlace.
  - **Hecho cuando:** el enlace abre la sala en otro dispositivo.

- [ ] `F4.18` **Frontend** · Pantalla de sala
  - Lista de jugadores que se actualiza sola, huecos marcados como bot y botón "Empezar" solo para el anfitrión.
  - **Hecho cuando:** dos navegadores ven los mismos cambios.

- [ ] `F4.19` **Frontend** · Botón "Otra partida" al terminar
  - En el resultado, vuelve a la sala con los mismos jugadores. Quien no quiera seguir puede salir.
  - **Hecho cuando:** cuatro navegadores juegan dos partidas sin compartir otro enlace.

- [ ] `F4.20` **Backend** · Tiempo límite por turno
  - 30 segundos por turno. Al agotarse, pasa; si tienes que abrir, echa tu carta natural más baja, o un 2 si no te queda otra.
  - **Hecho cuando:** hay tests de ambos casos con el reloj de Tokio en pausa.

- [ ] `F4.21` **Backend** · Tiempo límite en el intercambio
  - 30 segundos. Al agotarse, entrega las cartas más bajas.
  - **Hecho cuando:** un test con el reloj en pausa.

- [ ] `F4.22` **Frontend** · Cuenta atrás del turno
  - Barra o número junto al jugador que tiene el turno, calculado con la hora límite que envía el servidor.
  - **Hecho cuando:** coincide en dos navegadores con un segundo de margen.

- [ ] `F4.23` **Backend** · Sustituir por un bot a quien se desconecta
  - Tras 60 segundos sin conexión, un bot juega por él. Si vuelve, recupera su asiento.
  - **Hecho cuando:** hay tests de irse y de volver.

- [ ] `F4.24` **Frontend** · Mostrar quién está desconectado
  - Indica en cada rival si está conectado, desconectado o lo lleva un bot.
  - **Hecho cuando:** cerrar una pestaña se refleja en las demás.

- [ ] `F4.25` **Backend** · Borrar partidas y salas inactivas
  - Una tarea periódica elimina lo que lleve 30 minutos sin nadie conectado.
  - **Hecho cuando:** un test con el reloj en pausa comprueba que desaparecen.

- [ ] `F4.26` **Backend** · Test online de cuatro jugadores
  - Cuatro clientes WebSocket juegan una partida completa y uno se desconecta a mitad.
  - **Hecho cuando:** termina y los cuatro reciben la misma clasificación.

- [ ] `F4.27` **Frontend** · Animar las cartas
  - Reparto, carta de la mano a la mesa y limpieza de la mesa, con 200 a 400 ms. Respeta `prefers-reduced-motion`.
  - **Hecho cuando:** con movimiento reducido no hay animaciones.

- [ ] `F4.28` **Frontend** · Jugar solo con teclado
  - Flechas para moverte por la mano, espacio para seleccionar y Enter para echar. El foco siempre se ve.
  - **Hecho cuando:** juegas una ronda sin tocar el ratón.

- [ ] `F4.29` **Frontend** · Anunciar la partida al lector de pantalla
  - Región `aria-live` con frases como "Ana echa dos sietes. Te toca".
  - **Hecho cuando:** lo compruebas con VoiceOver o NVDA.

- [ ] `F4.30` **DevOps** · Levantar todo con Docker Compose
  - `docker-compose.yml` con los tres servicios y un proxy Caddy que reparte `/api` al backend y el resto al frontend. Solo el proxy publica puertos. Pasa `ORIGIN` al frontend con la dirección pública de la web.
  - **Hecho cuando:** `docker compose up` permite jugar una partida.

- [ ] `F4.31` **DevOps** · Compose de producción
  - Usa las imágenes publicadas, con `VERSION_BACKEND`, `VERSION_AI` y `VERSION_FRONTEND`. Añade comprobación de salud, reinicio automático y límite de memoria a cada servicio, y pon `SWAGGER=false` y `SECURE_COOKIES=true`.
  - **Hecho cuando:** arranca en tu ordenador con las imágenes publicadas y todos los servicios aparecen sanos.

- [ ] `F4.32` **Backend** · Apagado ordenado
  - Al recibir `SIGTERM`, deja de aceptar partidas nuevas, avisa a los jugadores y cierra los sockets. Hasta F5, las partidas en curso se pierden.
  - **Hecho cuando:** `docker stop` termina en menos de 10 segundos sin errores.

- [ ] `F4.33` **DevOps** · Preparar el servidor
  - Contrata un VPS pequeño, entra con clave SSH, desactiva el acceso por contraseña y abre solo los puertos 22, 80 y 443. Instala Docker.
  - **Hecho cuando:** entras por SSH con clave y no con contraseña.

- [ ] `F4.34` **DevOps** · Configurar dominio y HTTPS
  - Apunta el dominio al servidor y deja que Caddy gestione el certificado. Añade las cabeceras de seguridad básicas: HSTS, `X-Content-Type-Options` y una política de contenido (CSP).
  - **Hecho cuando:** la web abre con HTTPS y redirige desde HTTP.

- [ ] `F4.35` **DevOps** · Primer despliegue
  - Sube el Compose de producción y las variables, y arranca las imágenes publicadas.
  - **Hecho cuando:** juegas una partida desde tu móvil con datos, sin wifi.

- [ ] `F4.36` **DevOps** · Activar el despliegue automático
  - Copia `deploy/deploy.sh` al servidor, junto al Compose. Crea una clave SSH que solo pueda ejecutar ese script y guarda en cada repo los secretos `DEPLOY_SSH_KEY`, `DEPLOY_KNOWN_HOSTS`, `DEPLOY_USER` y `DEPLOY_HOST`. Después, pon la variable `DEPLOY_ENABLED` a `true`.
  - **Hecho cuando:** un tag nuevo de cada repo llega a producción sin entrar por SSH, y una versión rota vuelve sola a la anterior.

- [ ] `F4.37` **Frontend** · Probar con gente real
  - Juega con al menos dos amigos y apunta en issues lo que falle o no se entienda.
  - **Hecho cuando:** una partida completa sin ayuda por tu parte.

---

## F5 · Usuarios e historial

**Terminada cuando:** las partidas sobreviven a un reinicio del servidor.

Hasta aquí las partidas viven en memoria; la base de datos empieza en esta fase.

- [ ] `F5.01` **DevOps** · Añadir PostgreSQL al Compose
  - Servicio con volumen persistente y comprobación de salud, en desarrollo y producción. No publiques su puerto a internet.
  - **Hecho cuando:** los datos siguen ahí tras reiniciar el contenedor.

- [ ] `F5.02` **BD** · Conectar el servidor con `sqlx`
  - Crea el pool con `DATABASE_URL` e inclúyelo en el estado de la aplicación.
  - **Hecho cuando:** `/api/health` falla si la base de datos no responde.

- [ ] `F5.03` **BD** · Preparar las migraciones
  - Instala `sqlx-cli`, crea `migrations/` y guarda en Git los metadatos de consultas (`.sqlx`) para compilar sin base de datos.
  - **Hecho cuando:** `sqlx migrate run` funciona y el CI compila.

- [ ] `F5.04` **BD** · Tests con base de datos real
  - Usa `#[sqlx::test]`, que crea una base limpia por test, y añade PostgreSQL al workflow.
  - **Hecho cuando:** un test de ejemplo pasa en local y en CI.

- [ ] `F5.05` **BD** · Crear la tabla `users`
  - Identificador, nombre único sin distinguir mayúsculas, hash de la contraseña y fecha de alta.
  - **Hecho cuando:** un test comprueba que no caben "Ana" y "ana".

- [ ] `F5.06` **Backend** · Guardar contraseñas con Argon2
  - Funciones para crear y comprobar el hash con el crate `argon2`. Ejecútalas en `spawn_blocking`, porque son lentas a propósito.
  - **Hecho cuando:** hay tests de contraseña correcta e incorrecta.

- [ ] `F5.07` **Backend** · `POST /api/register`
  - Valida nombre de 3 a 20 caracteres y contraseña de 8 a 128. Responde 409 si el nombre existe.
  - **Hecho cuando:** hay tests de alta, nombre repetido y datos no válidos.

- [ ] `F5.08` **BD** · Crear la tabla `sessions`
  - Hash del token, usuario, fecha de creación y caducidad. Nunca el token en claro.
  - **Hecho cuando:** al borrar un usuario se borran sus sesiones.

- [ ] `F5.09` **Backend** · `POST /api/login`
  - Crea un token aleatorio, guarda su hash y lo envía en una cookie `HttpOnly`, `Secure` y `SameSite=Lax` de 30 días. El mismo error si falla el nombre o la contraseña.
  - **Hecho cuando:** hay tests de éxito y de ambos fallos.

- [ ] `F5.10` **Backend** · `POST /api/logout`
  - Borra la sesión de la base de datos y la cookie.
  - **Hecho cuando:** el token antiguo deja de servir.

- [ ] `F5.11` **Backend** · Extractor de usuario
  - Lee la cookie, busca la sesión sin caducar y entrega el usuario. Versión opcional para rutas que admiten invitados.
  - **Hecho cuando:** hay tests con sesión válida, caducada y sin sesión.

- [ ] `F5.12` **Backend** · Proteger las rutas que cambian datos
  - Comprueba el `Origin` en todas las peticiones `POST`, `PUT` y `DELETE`.
  - **Hecho cuando:** un test desde otro origen recibe 403.

- [ ] `F5.13` **Backend** · Limitar los intentos de login y registro
  - Máximo 5 por minuto por IP y por nombre. Obtén la IP del proxy solo si la petición viene de él.
  - **Hecho cuando:** el sexto intento recibe 429.

- [ ] `F5.14` **Frontend** · Página de registro
  - Formulario con errores junto a cada campo y compatible con gestores de contraseñas.
  - **Hecho cuando:** te registras y entras directamente.

- [ ] `F5.15` **Frontend** · Página de login
  - Formulario, mensaje de error genérico y vuelta a la página en la que estabas.
  - **Hecho cuando:** entras y ves tu nombre en la cabecera.

- [ ] `F5.16` **Frontend** · Cabecera con la sesión
  - Nombre y botón de salir, o enlaces a entrar y registrarse.
  - **Hecho cuando:** se actualiza sin recargar.

- [ ] `F5.17` **BD** · Crear la tabla `games`
  - Identificador, estado, semilla, número de rondas, versión de las reglas y fechas de inicio y fin.
  - **Hecho cuando:** la migración se aplica en limpio.

- [ ] `F5.18` **BD** · Crear la tabla `game_players`
  - Partida, asiento, usuario opcional, hash del identificador de invitado, si es bot, nombre, puesto final y puntos. Clave única por partida y asiento.
  - **Hecho cuando:** un test comprueba que no caben dos jugadores en un asiento.

- [ ] `F5.19` **BD** · Crear la tabla `actions`
  - Partida, número de orden, asiento y la jugada o intercambio en JSONB. Clave única por partida y número de orden.
  - **Hecho cuando:** un test comprueba que no se repite un número de orden.

- [ ] `F5.20` **Backend** · Guardar la partida al empezar
  - Inserta partida y participantes en una sola transacción.
  - **Hecho cuando:** si falla un participante, no queda la partida a medias.

- [ ] `F5.21` **Backend** · Guardar cada acción antes de comunicarla
  - La tarea de la partida guarda la acción y solo después la aplica y la envía. Si falla el guardado, avisa al jugador y no cambia nada.
  - **Hecho cuando:** un test con la base de datos caída comprueba que el estado no avanza.

- [ ] `F5.22` **Backend** · Guardar el resultado al terminar
  - Actualiza estado, fecha de fin, puestos y puntos en una transacción.
  - **Hecho cuando:** los datos guardados coinciden con la clasificación.

- [ ] `F5.23` **Backend** · Reconstruir una partida desde sus acciones
  - Función que parte de la semilla y repite las acciones en orden. Solo vale si la versión de las reglas es la misma.
  - **Hecho cuando:** el estado reconstruido es idéntico al original en 100 partidas al azar.

- [ ] `F5.24` **Backend** · Recuperar las partidas al arrancar
  - Carga las que estén en curso, las reconstruye y lanza su tarea. Las que fallen se marcan como canceladas, con un log.
  - **Hecho cuando:** reinicias el servidor a mitad y los jugadores siguen.

- [ ] `F5.25` **Backend** · Comprobar que la semilla no se filtra
  - Test que revisa todas las respuestas de una partida en curso. Quien tenga la semilla conoce todas las cartas.
  - **Hecho cuando:** el test falla si la añades a propósito a una respuesta.

- [ ] `F5.26` **Backend** · Unir las partidas de invitado a la cuenta
  - Al registrarse o entrar, asigna al usuario las partidas de su cookie de invitado que no tengan dueño.
  - **Hecho cuando:** un test juega como invitado, se registra y ve su partida.

- [ ] `F5.27` **BD** · Índice para el historial
  - Índice en `game_players` por usuario y partida. Compruébalo con `EXPLAIN` sobre datos de prueba.
  - **Hecho cuando:** la consulta del historial usa el índice.

- [ ] `F5.28` **Backend** · `GET /api/profile`
  - Nombre, partidas jugadas, victorias y veces que has sido presidente y culo.
  - **Hecho cuando:** un test con datos conocidos da las cifras esperadas.

- [ ] `F5.29` **Backend** · `GET /api/history`
  - Partidas terminadas, de 20 en 20, con fecha, rivales y puesto.
  - **Hecho cuando:** un test recorre tres páginas sin repetir ni saltar partidas.

- [ ] `F5.30` **Backend** · `GET /api/games/{id}/replay`
  - Devuelve los eventos de una partida terminada, solo a quien participó.
  - **Hecho cuando:** una partida en curso recibe 409 y alguien ajeno, 403.

- [ ] `F5.31` **Frontend** · Página de perfil
  - Muestra las estadísticas y el historial, con botón para cargar más.
  - **Hecho cuando:** coincide con lo que devuelve la API.

- [ ] `F5.32` **Backend** · `PUT /api/account/password`
  - Pide la contraseña actual, guarda la nueva y cierra las demás sesiones del usuario.
  - **Hecho cuando:** hay tests de contraseña actual errónea y de que las otras sesiones dejan de servir.

- [ ] `F5.33` **Frontend** · Cambiar la contraseña desde el perfil
  - Formulario con contraseña actual y nueva, compatible con gestores de contraseñas.
  - **Hecho cuando:** la cambias y puedes volver a entrar con la nueva.

- [ ] `F5.34` **Frontend** · Repetición de una partida
  - Reutiliza la mesa y los eventos, con botones de anterior, siguiente, reproducir y pausa.
  - **Hecho cuando:** puedes recorrer una partida entera hacia delante y hacia atrás.

- [ ] `F5.35` **Backend** · `DELETE /api/account`
  - Pide la contraseña, borra usuario y sesiones, y deja sus partidas como "Jugador eliminado" para los demás.
  - **Hecho cuando:** un test comprueba que no queda su nombre en ninguna tabla.

- [ ] `F5.36` **Frontend** · Borrar la cuenta desde el perfil
  - Aviso claro de que no se puede deshacer y campo de contraseña.
  - **Hecho cuando:** al terminar vuelves al inicio sin sesión.

- [ ] `F5.37` **Frontend** · Página de reglas
  - Explica el juego con ejemplos visuales del comodín, el corte y el salto. Se genera en el servidor.
  - **Hecho cuando:** el texto aparece con JavaScript desactivado.

- [ ] `F5.38` **Frontend** · Página de privacidad
  - Qué datos guardas, para qué, cuánto tiempo y cómo borrarlos. Revísala con alguien que sepa si abres la web al público.
  - **Hecho cuando:** está enlazada en el pie y en el registro.

- [ ] `F5.39` **Frontend** · Títulos, descripciones e imagen para compartir
  - Metadatos en inicio y reglas, `sitemap.xml` y `noindex` en partidas y salas.
  - **Hecho cuando:** el enlace muestra una vista previa al compartirlo.

- [ ] `F5.40` **DevOps** · Aplicar las migraciones al desplegar
  - El servidor las aplica al arrancar con `sqlx::migrate!`. Si fallan, se cierra y `deploy.sh` vuelve a la versión anterior. Escribe cada migración de forma que la versión anterior siga funcionando.
  - **Hecho cuando:** lo pruebas con una migración rota a propósito.

- [ ] `F5.41` **DevOps** · Copias de seguridad diarias
  - `pg_dump` programado, cifrado y guardado fuera del servidor, conservando 14 días.
  - **Hecho cuando:** hay una copia de hoy en otro sitio.

- [ ] `F5.42` **DevOps** · Probar a restaurar una copia
  - Restaura en una base vacía y escribe los pasos en el README.
  - **Hecho cuando:** el servidor arranca con los datos restaurados.

---

## F6 · Bot avanzado y ranking

**Terminada cuando:** el bot nuevo gana claramente al sencillo.

- [ ] `F6.01` **IA** · Deducir las cartas que faltan
  - Función que, con tu mano y las cartas ya jugadas de la vista, devuelve las que siguen en manos rivales.
  - **Hecho cuando:** un test comprueba que propias, jugadas y desconocidas suman 40.

- [ ] `F6.02` **IA** · Repartir las cartas desconocidas al azar
  - Genera un reparto posible respetando cuántas cartas tiene cada rival.
  - **Hecho cuando:** 1.000 repartos respetan las cantidades y no repiten cartas.

- [ ] `F6.03` **IA** · Reconstruir una ronda a partir de un reparto
  - Crea un `RoundState` simulado con tu vista y ese reparto. Si `game` necesita un constructor nuevo, publícalo en otro tag.
  - **Hecho cuando:** la vista generada desde ese estado coincide con la original.

- [ ] `F6.04` **IA** · Jugar una simulación hasta el final
  - Termina la ronda usando `RuleBot` para todos y devuelve tu puesto.
  - **Hecho cuando:** siempre termina y devuelve un puesto del 1 al 4.

- [ ] `F6.05` **IA** · `MonteCarloBot`: elegir jugada
  - Para cada jugada válida, simula N repartos, calcula el puesto medio y elige la mejor. Usa los mismos repartos para todas.
  - **Hecho cuando:** un test con una victoria inmediata la encuentra.

- [ ] `F6.06` **IA** · `MonteCarloBot`: elegir intercambio
  - Reutiliza la elección de `RuleBot`, que es suficiente para empezar.
  - **Hecho cuando:** siempre devuelve cartas válidas.

- [ ] `F6.07` **IA** · Medir la velocidad
  - Banco de pruebas con `criterion` para una simulación y una decisión completa.
  - **Hecho cuando:** el README recoge cuántas simulaciones por segundo hace.

- [ ] `F6.08` **IA** · Limitar el tiempo por decisión
  - Cambia el N fijo por un límite, por ejemplo 300 ms, y devuelve la mejor jugada hasta ese momento.
  - **Hecho cuando:** nunca supera el límite en más de 50 ms.

- [ ] `F6.09` **IA** · Repartir las simulaciones entre núcleos
  - Usa `rayon` y mide la mejora con el banco de pruebas.
  - **Hecho cuando:** el README compara uno y varios núcleos.

- [ ] `F6.10` **IA** · No bloquear el servicio mientras calcula
  - Lanza el cálculo fuera de los hilos de Tokio y limita cuántos se hacen a la vez.
  - **Hecho cuando:** `/health` responde rápido con 20 decisiones en marcha.

- [ ] `F6.11` **IA** · Comparar `MonteCarloBot` con `RuleBot`
  - Dos contra dos durante 1.000 partidas, con los asientos rotando.
  - **Hecho cuando:** consigue mejor puesto medio y está apuntado en el README.

- [ ] `F6.12` **IA** · Añadir niveles a la API
  - Campo `level` en las peticiones: fácil (`RandomBot`), medio (`RuleBot`) y difícil (`MonteCarloBot`). Medio por defecto.
  - **Hecho cuando:** hay un test por nivel.

- [ ] `F6.13` **Backend** · Elegir el nivel al crear la partida
  - Campo opcional en partidas y salas, que se envía a la IA y se guarda en la base de datos.
  - **Hecho cuando:** un test comprueba que llega a la IA.

- [ ] `F6.14` **Frontend** · Selector de dificultad
  - Fácil, medio y difícil al jugar contra la máquina y en la sala. Recuerda la última elección.
  - **Hecho cuando:** la partida usa el nivel elegido.

- [ ] `F6.15` **BD** · Crear la tabla `scores`
  - Usuario, partida, puntos ganados y fecha, única por usuario y partida.
  - **Hecho cuando:** un test comprueba que una partida no puntúa dos veces.

- [ ] `F6.16` **Backend** · Sumar puntos al ranking
  - Al terminar una partida con al menos dos personas registradas, guarda los puntos de cada una. Contra bots no puntúa.
  - **Hecho cuando:** hay tests de ambos casos.

- [ ] `F6.17` **Backend** · `GET /api/leaderboard`
  - Los 100 primeros del mes y tu posición aunque no estés entre ellos.
  - **Hecho cuando:** un test con empates da un orden estable.

- [ ] `F6.18` **Frontend** · Página de ranking
  - Tabla con posición, nombre y puntos, y tu fila destacada.
  - **Hecho cuando:** se lee bien a 360 px.

- [ ] `F6.19` **Backend** · Cola de partida rápida
  - Los jugadores entran en una cola; al juntarse cuatro, o a los 30 segundos con bots, empieza la partida.
  - **Hecho cuando:** hay tests de cuatro jugadores, de espera agotada y de salir de la cola.

- [ ] `F6.20` **Frontend** · Botón "Partida rápida"
  - Pantalla de espera con tiempo, jugadores encontrados y botón de cancelar.
  - **Hecho cuando:** dos navegadores acaban en la misma partida.

- [ ] `F6.21` **Backend** · Definir `SpectatorView`
  - Vista sin la mano de nadie: solo mesa, turnos, número de cartas y puestos.
  - **Hecho cuando:** un test comprueba que no contiene cartas sin jugar.

- [ ] `F6.22` **Backend** · Entrar como espectador
  - Conexión WebSocket de solo lectura, si el anfitrión lo permite. Máximo 20 por partida.
  - **Hecho cuando:** un espectador no puede enviar jugadas.

- [ ] `F6.23` **Frontend** · Pantalla de espectador
  - La mesa sin controles de juego y con el número de espectadores.
  - **Hecho cuando:** sigues una partida en directo.

- [ ] `F6.24` **Frontend** · Test de extremo a extremo contra bots
  - Con Playwright, crea una partida y juega una ronda entera.
  - **Hecho cuando:** pasa en CI contra los servicios reales.

- [ ] `F6.25` **Frontend** · Test de extremo a extremo online
  - Dos navegadores crean sala, se unen y juegan varios turnos.
  - **Hecho cuando:** pasa en CI.

- [ ] `F6.26` **DevOps** · Publicar métricas
  - Ruta de métricas en backend e IA, no accesible desde internet: partidas activas, conexiones, errores y tiempo de respuesta de la IA.
  - **Hecho cuando:** Prometheus recoge los datos.

- [ ] `F6.27` **DevOps** · Panel y alertas
  - Panel en Grafana y aviso al móvil o correo si la web cae o suben los errores.
  - **Hecho cuando:** apagas un servicio y recibes el aviso.

- [ ] `F6.28` **DevOps** · Registrar los errores del navegador y del servidor
  - Envía los errores a un servicio como Sentry, sin datos personales ni cartas.
  - **Hecho cuando:** un error provocado aparece con su traza.

- [ ] `F6.29` **DevOps** · Prueba de carga
  - Programa que simula 200 partidas a la vez por WebSocket y mide tiempos, errores y memoria.
  - **Hecho cuando:** el README recoge el límite encontrado y qué falla primero.

---

## Para más adelante

- [ ] Recuperar la contraseña por correo
- [ ] Filtrar nombres ofensivos y poder denunciar a un jugador
- [ ] Torneos
- [ ] Chat, con moderación y opción de silenciar
- [ ] Más juegos: brisca, cuatrola, tute, escoba, chinchón
- [ ] Versión instalable (PWA)
