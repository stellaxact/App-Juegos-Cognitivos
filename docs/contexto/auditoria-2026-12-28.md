# Auditoría del 28-12-2026

Punto de partida: 8 de 33 pruebas del cliente fallaban y la del servidor estaba
vacía. Resultado: 82 pruebas del cliente, todas pasan.

## Corregido

### Lógica

| Fallo | Efecto |
| --- | --- |
| Dar jaque al bot cerraba la partida | Se mostraba como derrota |
| Puzzles «Jaque del caballo» y «Batería de gran diagonal» sin solución | Imposibles de superar |
| Retos de 2048 con 45 y 70 movimientos | Imposibles por aritmética; ahora 160 y 300 |
| Intermedio, Maestro y Gran Maestro jugaban igual | El Gran Maestro regalaba la dama |
| Sin tablas por material, 50 jugadas o repetición | Finales sin término |
| Número de jugada del FEN mal contado | FEN incorrecto |
| Tablero y relojes del 1 vs 1 invertidos | Cada jugador veía sus piezas arriba |
| El 1 vs 1 enviaba dos abandonos y no permitía otra partida | Posible doble penalización |
| Acertijo «de dos cifras» con tres cifras | 66 % de los casos en nivel 20 |
| Un reto abandonado se cobraba al ganar otro juego | Premio indebido |
| Reintentar Ecuación repetía la solución recién mostrada | Nivel regalado |
| Al perder un reto fijo se mostraba su solución | Reto regalado |
| Retos de Hanoi admitían un movimiento de más | No coincidía con el texto |
| Los diálogos mostraban premios que no se daban | Por ejemplo «+10» monedas en Ajedrez |

### Seguridad y economía

- Los anuncios pagaban al instante, sin mostrar nada. Ahora duran 5 s.
- Dos compras simultáneas podían cobrar dos veces.
- La app decía estar conectada sin haber abierto ninguna conexión.
- La conexión exige cifrado fuera del propio equipo y valida los mensajes.
- No se encontraron claves ni contraseñas en el código.

### Rendimiento e interfaz

- Ajedrez recalculaba todas las jugadas legales varias veces por segundo.
- Desbordamientos en Sudoku y en Ajedrez para móvil.

## Pendiente

| Asunto | Prioridad |
| --- | --- |
| Escribir el servidor o retirar Top mundial y 1 vs 1 de la app | Alta |
| El 1 vs 1 se vende por 20 🪙 sin que haya servidor | Alta |
| Anuncios reales: conectar un SDK que confirme la visualización | Media |
| Medir el ELO real de los bots | Baja |
| La meta de 2048 es 8192 del nivel 8 al 20: salto muy duro | Baja |
| `google_fonts` descarga las fuentes de Google en el primer uso | Baja |
| `http` está en `pubspec.yaml` y no se usa | Baja |
