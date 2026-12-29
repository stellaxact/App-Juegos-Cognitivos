# Pruebas y validación automática

## Ejecutar

```
sh tool/validar.sh      # análisis y pruebas a la vez (unos 15 s)
flutter test            # solo pruebas
flutter test --coverage # cobertura en coverage/lcov.info
```

`probar.bat` hace lo mismo más la compilación web y guarda un informe.

## Qué cubre cada archivo de `test/`

| Archivo | Cubre |
| --- | --- |
| `motor_ajedrez_test` | Reglas contra valores perft conocidos, tablas, promoción y fuerza de los bots |
| `ajedrez_test`, `ajedrez_bot_test` | FEN, enroque, mates y solución de los 11 puzzles |
| `pantallas_juegos_test` | Los 14 juegos en móvil y escritorio (niveles 1, 10 y 20) y partidas ganadas |
| `logica_juegos_test` | Retos superables, Sudokus únicos, economía, anuncios y regresiones |
| `servicio_test` | Conexión, mensajes no válidos, desconexión y tablero 1 vs 1 |
| `cuenta_test` | Login con un proveedor falso: Google, correo, errores y Firebase caído |
| `nube_test` | Unión de progresos, sincronización, varias cuentas, borrado y foto |
| `comunidad_test`, `desbloqueos_test`, `navegacion_test`, `retos_test` | Recorridos por la interfaz |
| `nerdle_test`, `regresion_test`, `widget_test` | Ecuación, acertijos, cálculo, pistas y tableros |

`test/apoyo/canal_falso.dart` simula al servidor.

## Al subir cambios

1. **En el equipo:** `.githooks/pre-push` ejecuta `tool/validar.sh` y cancela el
   `git push` si algo falla. Se activa una vez por copia del repositorio:

   ```
   git config core.hooksPath .githooks
   ```

2. **En GitHub:** `.github/workflows/pruebas.yml` se ejecuta en cada push y pull
   request. Lanza en paralelo análisis, tests, compilación web, reglas y servidor, con
   Flutter 3.44.6 y las acciones fijadas por SHA.

Para que GitHub impida fusionar con pruebas en rojo hay que marcar esos trabajos
como obligatorios en *Settings → Branches*.

## Reglas de Firestore

El trabajo **Reglas de Firestore** prueba `firestore.rules` con el emulador. Solo
corre en GitHub; en local, ver [login](login.md#probar-las-reglas).

## Servidor

`server/test/servidor_test.dart` está vacío. La validación lo avisa y sigue; en
cuanto tenga contenido, sus pruebas se ejecutan solas.
