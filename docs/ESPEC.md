# Especificación del producto · Númina

## 1. Alcance y origen

El proyecto comenzó como una app Flutter de juegos cognitivos (MenteGame) con 8
juegos y progreso local. Tras la auditoría inicial se amplió a **Númina**:
14 juegos, motor de ajedrez compartido cliente/servidor, economía de moneda
única, tienda, anuncios recompensados simulados, cuenta anónima, Top mundial y
ajedrez 1 vs 1 online **sin apuestas**.

## 2. Correcciones de la auditoría inicial

- `_abrir` crasheaba al pulsar juegos no implementados: ahora los 14 juegos
  están disponibles y ninguno abre una pantalla vacía.
- 2048 llamaba `aparecer()` dos veces al iniciar.
- Motor de ajedrez: `aplicar()` no alternaba el turno y `_legalesDesde()` no
  verificaba de quién era el turno.
- Ajedrez se abría dentro de `Marco` (barra duplicada, tablero limitado a
  440 px): ahora es pantalla completa adaptable.
- Barra superior con desbordamiento en ~800 px: oculta etiquetas según ancho.
- Acertijos matemáticos: generador ampliado a **12 familias** con elección
  aleatoria sin repetir el tipo consecutivo (antes había puzzles estáticos).
- Cálculo mental: generador por niveles con repertorio creciente (sumas,
  restas, productos, divisiones exactas, paréntesis, cuadrados, porcentajes),
  sin limitarse a las tres operaciones más difíciles.
- Ecuación (Nerdle): la tecla física `=` funciona en teclados donde requiere
  Shift; las pistas priorizan el signo `=`, no se repiten y están limitadas a 3.
- Sudoku: se registra `inicio` para logros de rapidez, el cronómetro se detiene
  al ganar, el diálogo de victoria no se puede cerrar accidentalmente y las
  pistas están limitadas a 3 y solo sobre celdas vacías.
- Puzzles de ajedrez: `matesEnUna()` calcula todos los jaques mate legales de
  una jugada; la pista resalta todas las casillas válidas y se acepta **cualquier**
  jaque mate (corrige `dama-esquina`, que tiene 4 mates y una `solución` fija).

## 3. Diseño visual y navegación

- Barra superior fija: avatar, nombre, XP/racha y monedas; barra inferior con
  *Inicio, Juegos, Retos, Comunidad, Perfil*.
- Tema oscuro por defecto (`#181715` fondo, `#242220` superficies), acento
  verde (`#81B64C`), tarjetas de 18 px y botones de 12 px (inspirado en Chess.com).
- Inicio: bienvenida, estadísticas, progreso por juego, «Jugar», botón
  «Gana monedas» y acceso al desafío sorpresa.
- Al pulsar **Ajedrez** en el catálogo se abre un selector de dos botones:
  **«Jugar con bots»** y **«Puzzles de ajedrez»**.

## 4. Juegos y progresión

**14 juegos × 20 niveles** (+50 XP y pocas monedas al subir de nivel; +20 XP al
repetir el nivel máximo, sin monedas). Rango: Aprendiz → Intermedio → Avanzado
→ Experto → Maestro.

| Juego | Detalle |
| --- | --- |
| Sudoku | 3 dificultades × 20 niveles, solución única, ≤3 pistas |
| Ecuación | 8 caracteres, precedencia, valoración con repeticiones, 6/5/4 intentos, ≤3 pistas |
| Ajedrez | Motor FIDE compartido, alfa-beta + quiescence, bots 600/1100/1700/2200, 11 puzzles |
| 2048 | Meta 64 → 8192 |
| Torres de Hanoi | 3 → 9 discos, mínimo teórico |
| Cálculo mental | 12 familias de operaciones por nivel |
| Mastermind | 4/5/6 cifras |
| Memoria numérica | 4 → 14 dígitos |
| Kakuro, Nonogram, KenKen, Crucigramas matemáticos, Secuencias y patrones, Acertijos matemáticos | Juegos `porNivel` con retos encadenables (`siguiente`) |

`retos.dart` reúne **50 retos fijos** de los 14 juegos (+60 XP y 3/5/8 🪙 la
primera vez) y `retoAleatorio()` para el modo sorpresa sin repetir el anterior.

## 5. Economía de moneda única

- **Una sola moneda** (`progreso.monedas`, 🪙) para tienda, modo aleatorio y 1
  vs 1. El **XP** es independiente.
- Ingresos escasos por juego según dificultad (2–6 🪙 por subida de nivel,
  3–8 🪙 por reto nuevo), con **tope diario de 50 🪙**.
- **Gana monedas**: anuncios recompensados simulados (+2 🪙, máximo 5/día,
  cooldown 60 s). Sin SDK de anuncios ni dinero real; el punto de entrega está
  preparado para conectar un proveedor que confirme la visualización completa.
- **Modo aleatorio**: 1 partida gratis al día, luego **−3 🪙**, solo si hay saldo.
- **Tienda** (`tienda.dart`): avatares y tableros (pares de colores), con
  equipamiento **por juego** (`tablero_<Juego>`) y herencia del tablero global.
- `Progreso` mantiene un asiento local y una lista de pendientes; la app
  funciona offline y sincroniza con la cuenta anónima al conectar.

## 6. Cuenta anónima y servidor autoritativo

- La app genera un UUID en `SharedPreferences` (`cuentaAnonimaId`) y lo envía al
  servidor en el primer mensaje WebSocket. El nombre es editable.
- Paquete compartido `shared/` (`numina_ajedrez`, Dart puro): reglas FIDE, FEN,
  generación de jugadas legales, evaluación y motor; cliente y servidor validan
  con el mismo código.
- `server/` (Shelf + WebSocket): `Reglas`, `Cuenta`, `Partida`, `EstadoServidor`
  y `ServidorNuminaHttp`, con persistencia en `data/estado.json`.
- Endpoints REST: `/api/top`, `/api/cuenta`, `/api/progreso`, `/api/monedas`,
  `/api/anuncio`; WebSocket `/ws` con mensajes `identificar`, `sincronizar`,
  `monedas`, `anuncio`, `emparejar`, `cancelar`, `jugada`, `abandonar`, `ping`,
  y respuesta `bienvenida` con `cuenta` y `reglas`.

### 1 vs 1 online: no es una apuesta

Apto para todas las edades. **Sin bote entre jugadores**, sin elegir importe,
sin posibilidad de perder más del saldo, sin compra ni canje de monedas.
Economía fija aplicada por el servidor:

| Concepto | Regla |
| --- | --- |
| Entrada | −2 🪙, condonada si el saldo < 2 |
| Victoria | +8 🪙 (neto +6 🪙) |
| Derrota | −3 🪙 adicionales (neto −5 🪙) |
| Tablas | devuelve la entrada (neto 0) |
| Abandono / desconexión > 60 s | −5 🪙 + bloqueo 120 s |
| Saldo | nunca negativo |

Reloj de 10 minutos por jugador, ELO inicial 1200 (K = 32), `esApuesta: false`.
El Top mundial se ordena por niveles, XP, retos, racha y ELO/victorias online.

## 7. Arranque

    # Cliente
    flutter pub get && flutter analyze && flutter test
    flutter run -d chrome

    # Servidor (opcional; sin él la app funciona offline)
    cd server
    dart pub get && dart analyze && dart test
    dart run bin/server.dart 8080

`PUERTO` y `NUMINA_DATA` configuran el servidor; `NUMINA_URL` (dart-define)
configura la URL del cliente, que por defecto usa `http://localhost:8080`.

## 8. Pruebas y verificación

- `flutter analyze` → sin problemas.
- `flutter test` → **34 tests**: motores, bots y puzzles de ajedrez, Sudoku,
  Ecuación, retos, navegación, regresión (acertijos, cálculo, pistas, dama-esquina,
  economía local, personalización) y comunidad (Top, 1 vs 1 sin servidor,
  «Gana monedas», tecla `=`).
- `flutter build web` → compilación web correcta.
- `server: dart analyze` → sin problemas; `dart test` → **7 tests** (entrada
  condonada, saldo no negativo, anuncios, Top, jugada ilegal, tablas y
  desconexión > 60 s).

## 9. Estado y límites conocidos

- Los anuncios son una simulación en cliente; no hay SDK ni ingresos reales.
- Las cuentas son anónimas: no hay contraseña ni recuperación entre dispositivos.
- El servidor se ejecuta en local por defecto; para producción requiere HTTPS,
  persistencia compartida y supervisión de procesos.
