# Modelos y datos

## Clases principales

| Clase | Archivo | Papel |
| --- | --- | --- |
| `Progreso` | `progreso.dart` | XP, niveles, monedas, compras, racha y retos |
| `Reto` | `retos.dart` | Reto con `juego`, `dificultad` y `datos` propios del juego |
| `Articulo` | `tienda.dart` | Avatar, tablero o marco con precio |
| `Servicio` | `servicio.dart` | Cuenta anónima, conexión y eventos |
| `Cuenta`, `Usuario` | `cuenta.dart` | Sesión del jugador; `ProveedorCuenta` es la interfaz con Firebase |
| `Nube` | `nube.dart` | Sincronización; `AlmacenNube` es la interfaz con Firestore |
| `EstadoAjedrez` | `shared/` | Tablero de 64 casillas (0 = a8, 63 = h1), turno, enroques, al paso y contadores |
| `Jugada` | `shared/` | `desde`, `hasta` y `promo` (`wQ`, `bN`…) |
| `RetoAjedrez` | `shared/` | FEN y solución de un mate en 1 |
| `Sudoku` | `sudoku_motor.dart` | `inicial` y `solucion`; siempre igual por dificultad y nivel |
| `RetoEcuacion` | `nerdle_motor.dart` | Ecuación fija de 8 caracteres |

## Claves en SharedPreferences

| Clave | Contenido |
| --- | --- |
| `cuentaAnonimaId`, `nombreJugador` | Identidad anónima (UUID) y nombre visible |
| `xp`, `monedas`, `movimientos` | Saldos y últimos 50 asientos |
| `nivel_<juego>` | Nivel actual; Sudoku usa `nivel_Sudoku-facil`, `-media`, `-dificil` |
| `retos_completados`, `compras` | Listas de identificadores |
| `equipado_<tipo>` | `avatar`, `marco`, `tablero`, `tablero_<juego>` |
| `racha`, `ultimoDia`, `rapidas`, `relampago` | Racha y trofeos |
| `diaGanado`, `ganadoHoy`, `diaAnuncio`, `anunciosHoy`, `diaAzar` | Contadores diarios |
| `ayuda_<juego>` | Ayuda ya mostrada |
| `nube_dueno`, `nube_base`, `nube_envio`, `nube_respaldo_<uid>` | Estado de la sincronización ([login](login.md)) |

Desbloqueos dentro de `compras`: `desbloqueo_<juego>`, `desbloqueo_aleatorio`,
`desbloqueo_1vs1`.

## Economía

| Concepto | Valor |
| --- | --- |
| Subir de nivel | 50 XP y 2–5 🪙 |
| Repetir el nivel 20 | 20 XP, sin monedas |
| Reto nuevo | 60 XP y 3 / 5 / 8 🪙 |
| Tope diario por jugar | 50 🪙 |
| Anuncio | 2 🪙, sin límite diario y fuera del tope |
| Anuncio de desbloqueo | Abre el juego; no da monedas |
| Reto sorpresa | 1 gratis al día, después 3 🪙 |
| Juegos | 20–30 🪙 o un anuncio |
| 1 vs 1 | 20 🪙 |

El jugador puede modificar sus datos, en el dispositivo y en la nube. No deben usarse para una
clasificación o algo de valor sin un servidor que los valide.

## Mensajes WebSocket que espera el cliente

| Sentido | `tipo` |
| --- | --- |
| Cliente → servidor | `identificar`, `emparejar`, `cancelar`, `jugada`, `abandonar` |
| Servidor → cliente | `bienvenida`, `cuenta`, `buscando`, `cancelado`, `partida`, `jugada`, `reloj`, `rivalDesconectado`, `rivalReconectado`, `resultado`, `error` |
