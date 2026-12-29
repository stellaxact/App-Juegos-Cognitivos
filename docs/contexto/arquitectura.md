# Arquitectura

![Diagrama de arquitectura](../img/arquitectura.svg)

El diagrama se genera con `python tool/diagrama_arquitectura.py`.

```
lib/main.dart            Inicio, catálogo, retos, perfil y apertura de juegos
lib/theme.dart           Colores y tema (TemaApp)
lib/src/progreso.dart    Estado del jugador (global `progreso`)
lib/src/servicio.dart    Conexión WebSocket (global `servicio`)
lib/src/retos.dart       Los 51 retos y el sorteo aleatorio
lib/src/anuncios.dart    Anuncio simulado de 5 s
lib/src/desbloqueos.dart Diálogos de desbloqueo
lib/src/tienda.dart      Avatares, tableros y marcos
lib/src/comunidad.dart   Top mundial y ajedrez 1 vs 1
lib/src/cuenta*.dart     Login opcional con Firebase (ver login.md)
lib/src/widgets.dart     Marco, botones, tarjetas y terminar()
lib/src/juegos/          Un archivo por juego; `*_motor.dart` es lógica pura
shared/                  Paquete numina_ajedrez: reglas, bots y puzzles
server/                  VACÍO (solo pubspec)
```

## Estado

`progreso` y `servicio` son `ChangeNotifier` globales. Las pantallas los
escuchan con `ListenableBuilder`. Las partidas guardan su estado en su `State` y
no se conservan al salir.

## Flujo de una partida

1. `_abrirJuego` comprueba el bloqueo y crea la pantalla del nivel.
2. Ajedrez, Ecuación y Sudoku tienen pantalla propia; el resto va en `Marco`.
3. Al ganar se llama a `terminar()` o `progreso.completar(juego, nivel)`.
4. `completar` solo premia si el nivel ganado es el actual del juego.

## Flujo de un reto

- Los juegos con `retoId` llaman a `progreso.completarReto(id)`.
- Kakuro, Nonogram, KenKen, Crucigramas, Secuencias y Acertijos usan
  `progreso.retoPendiente`, que `completar` cobra solo si coincide el juego.

## Bots de ajedrez

| Bot | Búsqueda |
| --- | --- |
| Novato | Al azar; da mate en 1 si existe |
| Intermedio | Mejor jugada propia, sin mirar la respuesta |
| Maestro | Alfa-beta a 2 medias jugadas + capturas |
| Gran Maestro | Alfa-beta a 4 medias jugadas + capturas |

Límite de 2,5 s (650 ms en web). Maestro y Gran Maestro usan `compute`; en la web
no hay hilo aparte y la interfaz se detiene ese tiempo. El ELO es orientativo:
no se ha medido.

## Conexión

`servicio.conectar()` abre `<NUMINA_URL>/ws`, envía `identificar` y solo se
considera en línea al recibir `bienvenida`. Se rechaza `http://` salvo en el
propio equipo, y se descarta todo mensaje que no sea un objeto JSON.
