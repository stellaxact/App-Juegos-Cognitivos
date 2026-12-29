# Númina · Juegos cognitivos

[![Pruebas](https://img.shields.io/github/actions/workflow/status/stellaxact/App-Juegos-Cognitivos/pruebas.yml?branch=main&label=pruebas&logo=githubactions&logoColor=white)](https://github.com/stellaxact/App-Juegos-Cognitivos/actions/workflows/pruebas.yml)
![Versión](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fstellaxact%2FApp-Juegos-Cognitivos%2Fmain%2Fpubspec.yaml&query=%24.version&label=versi%C3%B3n&prefix=v&color=6D4AFF)
![Flutter 3.44.6](https://img.shields.io/badge/Flutter-3.44.6-02569B?logo=flutter&logoColor=white)
![Dart 3.12.2](https://img.shields.io/badge/Dart-3.12.2-0175C2?logo=dart&logoColor=white)
![Plataformas: web, Windows y Android](https://img.shields.io/badge/plataformas-web%20%7C%20Windows%20%7C%20Android-2EC4B6)
![14 juegos](https://img.shields.io/badge/juegos-14-8B5CF6)
![Servidor inactivo](https://img.shields.io/badge/servidor-inactivo-E5484D)
<!-- Cuando el servidor esté publicado, cambiar el badge anterior por este, que
     consulta la dirección y muestra "activo" o "inactivo" (DOMINIO = el real):
![Servidor](https://img.shields.io/website?url=https%3A%2F%2FDOMINIO%2Fsalud&label=servidor&up_message=activo&down_message=inactivo)
-->

Plataforma de entrenamiento mental en Flutter/Dart con **identidad visual propia**
(noche azulada con acentos turquesa, violeta, coral y oro, sin imitar a otros
productos): **14 juegos**, **20 niveles por juego**, **51 retos fijos**, modo de
retos aleatorios, tienda ampliada, desbloqueos por monedas o anuncios, economía
de una sola moneda, cuenta anónima, Top mundial y ajedrez **1 vs 1 online sin
apuestas**.

## Descargar para Android

[![Descargar APK](https://img.shields.io/badge/Descargar-APK%20para%20Android-3DDC84?logo=android&logoColor=white)](https://github.com/stellaxact/App-Juegos-Cognitivos/releases)

Abre la versión más reciente, descarga el archivo `.apk` y ábrelo en el móvil.
Android pedirá permiso para instalar apps de fuera de la tienda. Es una versión
de pruebas: el 1 vs 1 y el Top mundial aún no funcionan.

## Juegos disponibles (14)

| Juego | Acceso | Mecánica y progresión |
| --- | --- | --- |
| Ajedrez | Gratis | Selector al abrirlo: **«Jugar con bots»** o **«Puzzles de ajedrez»**. Motor alfa-beta/quiescence con reglas FIDE compartido con el servidor; bots por nivel (Novato 600, Intermedio 1100, Maestro 1700, Gran Maestro 2200 ELO) y 11 mates en 1 |
| Sudoku | Gratis | 3 dificultades × 20 niveles; solución única garantizada, máximo 3 pistas por partida |
| Torres de Hanoi | Gratis | De 3 a 9 discos según el nivel, tablero luminoso y colorido, barra de avance y mensajes de ánimo |
| Ecuación | 🪙 20 o anuncio | Inspirado en **Nerdle**: deduce una ecuación de 8 caracteres con teclado físico/en pantalla (incluida la tecla `=`), colores por posición, hasta 3 pistas no repetidas y 6 → 5 → 4 intentos |
| 2048 | 🪙 20 o anuncio | Meta creciente por nivel (64 → 8192), controles por botones o deslizamiento |
| Cálculo mental | 🪙 20 o anuncio | Generador por niveles con sumas, restas, productos, divisiones, paréntesis, cuadrados y porcentajes |
| Mastermind | 🪙 25 o anuncio | Código de 4, 5 o 6 cifras, más rango de números y menos intentos en niveles altos |
| Memoria numérica | 🪙 25 o anuncio | De 4 a 14 dígitos con tiempo de exposición cada vez más corto |
| Secuencias y patrones | 🪙 25 o anuncio | Razonamiento inductivo con generación por nivel |
| Acertijos matemáticos | 🪙 25 o anuncio | 12 familias de acertijos generados al azar, sin repetir el tipo consecutivo |
| Kakuro | 🪙 30 o anuncio | Sumas cruzadas con restricciones por casilla |
| Nonogram | 🪙 30 o anuncio | Pintar celdas a partir de pistas numéricas de filas y columnas |
| KenKen | 🪙 30 o anuncio | Operaciones en rejilla con jaulas sin repetición |
| Crucigramas matemáticos | 🪙 30 o anuncio | Operaciones cruzadas sobre una cuadrícula |

### Reglas de desbloqueo

- **Gratis para siempre**: Ajedrez, Sudoku y Torres de Hanoi.
- **Los otros 11 juegos**: se abren de forma permanente **con monedas ganadas
  jugando** o **viendo un anuncio recompensado completo** (a elegir por el
  jugador). Los retos y el catálogo muestran el candado y el precio.
- **Reto sorpresa (modo aleatorio)**: **solo se desbloquea viendo un anuncio**
  (una sola vez). Después sortea únicamente entre juegos desbloqueados:
  1 partida gratis al día y luego **3 🪙** por partida.
- **Ajedrez 1 vs 1 online**: **solo se desbloquea con monedas** (🪙 20), nunca
  con anuncios.

## Retos y modo aleatorio

- **Centro de retos** con filtros: *Todos*, *Aleatorio* o cualquiera de los 14
  juegos, mostrando superados, candados y permitiendo repetirlos.
- **51 retos fijos**: 11 mates de ajedrez (se acepta **cualquier** jaque mate en
  una jugada), 6 ecuaciones, 3 Sudoku, metas de 2048 y Hanoi, cálculo,
  Mastermind, memoria y 3 retos por cada juego nuevo.
- **Reto sorpresa**: elige juego y reto al azar y permite encadenar otro sin
  repetir el anterior. Los 6 juegos `porNivel` encadenan `siguiente`.
- Recompensa por reto nuevo: **+60 XP** y **3/5/8 🪙** según dificultad.

## Economía: una sola moneda

- Todo se paga con `progreso.monedas` (🪙); el **XP** es independiente y solo
  sirve para progresar. Subir de nivel da +50 XP y `2 + (nivel − 1) ~/ 5` 🪙
  (sin recompensa por repetir el nivel máximo).
- **Tope diario de 50 🪙** ganadas jugando (los anuncios no cuentan).
- **Gana monedas**: anuncios simulados de 5 s, **2 🪙** cada uno y **sin límite
  diario**. Solo pagan si se ven enteros. No hay dinero real ni canje de monedas.
- **Tienda y comunidad**: botón de anuncio recompensado de gran tamaño con
  progreso diario, lista de desbloqueos, **12 avatares**, **10 tableros**,
  **6 marcos de perfil**, personalización de tablero global y por juego
  (Ajedrez, Sudoku…) y **tabla de posiciones mundial** por XP, niveles, retos,
  racha y ELO.
- Los asientos locales se guardan en `SharedPreferences` y se sincronizan con la
  cuenta anónima al conectar; la app funciona **offline**.

## Cuenta anónima, Top mundial y 1 vs 1

- Al arrancar se genera un UUID anónimo persistido en `SharedPreferences`
  (`cuentaAnonimaId`) y se envía al servidor al conectarse. Se puede editar el
  nombre visible desde «Comunidad»/«Perfil».
- **Top mundial** por niveles, XP, retos, racha y ELO/victorias online,
  disponible tanto en «Comunidad» como en la tienda.
- **Ajedrez 1 vs 1 online**: **no es una apuesta**, apto para todas las edades.
  No hay bote entre jugadores, no se elige el importe, no se puede perder más
  que el saldo, y las monedas no se compran ni se canjean. El servidor es
  autoritativo y aplica una economía fija:

  | Concepto | Monedas |
  | --- | --- |
  | Acceso permanente | −20 🪙 (una sola vez) |
  | Entrada fija por partida | −2 🪙 (condonada si el saldo < 2) |
  | Victoria | +8 🪙 (neto +6 🪙) |
  | Derrota | −3 🪙 adicionales (neto −5 🪙) |
  | Tablas | devuelve la entrada (neto 0) |
  | Abandono / desconexión > 60 s | −5 🪙 + bloqueo temporal de 120 s |

  El saldo nunca baja de 0. Partida a 10 minutos con reloj y ELO inicial 1200
  (K = 32).

## Estado del servidor

> **Pendiente.** Los archivos de `server/` están vacíos. El Top mundial y el
> 1 vs 1 descritos arriba son el diseño previsto: hoy la app avisa de que no
> puede conectar. El resto funciona sin conexión.

## Arquitectura

![Arquitectura de Númina: las pantallas abren los juegos, la tienda y la comunidad; los juegos premian en el progreso, que se guarda en el dispositivo y, con una cuenta opcional, se copia a Firebase; la conexión usará un servidor aún pendiente](docs/img/arquitectura.svg)

- **Estado:** `progreso`, `servicio`, `cuenta` y `nube` son objetos globales
  `ChangeNotifier`; las pantallas se redibujan cuando cambian.
- **Juegos:** cada uno tiene su archivo. Al ganar avisan a `progreso`, el único
  que da XP y monedas.
- **Cuenta y nube:** el login es opcional (Firebase). Con sesión iniciada, el
  progreso se copia a Firestore; el juego lee siempre del dispositivo.
- **Ajedrez:** las reglas viven en un paquete aparte (`shared/`) para que el
  futuro servidor use las mismas que la app.
- **Sin conexión:** todo funciona en el dispositivo, salvo el Top mundial y el
  1 vs 1.

Más detalle en [docs/contexto/arquitectura.md](docs/contexto/arquitectura.md).

### Carpetas

    lib/
      main.dart                    # portada, catálogo, retos, perfil, selector Ajedrez
      theme.dart                   # identidad visual, paleta y tema oscuro
      src/
        progreso.dart              # niveles, XP, moneda única, tope, desbloqueos, anuncios
        anuncios.dart              # anuncio recompensado unificado cliente/servidor
        desbloqueos.dart           # hojas de desbloqueo de juegos, aleatorio y 1 vs 1
        widgets.dart, barra.dart   # navegación, tarjetas, botones, Marco, terminar()
        retos.dart                 # 51 retos y generador aleatorio filtrable
        tienda.dart                # artículos, desbloqueos, anuncio grande y Top mundial
        servicio.dart              # HTTP/WebSocket, cuenta anónima, sincronización
        comunidad.dart             # Top mundial y Ajedrez 1 vs 1
        cuenta*.dart               # login opcional con Firebase (docs/contexto/login.md)
        nube*.dart, fusion.dart    # copia del progreso en Firestore
        avatar.dart                # foto de Google o avatar de la tienda
        ganar_monedas.dart         # anuncios recompensados
        juegos/                    # motores y pantallas de los 14 juegos
    shared/                        # paquete numina_ajedrez (Dart puro, cliente y servidor)
    server/                        # servidor previsto (archivos vacíos)
      bin/server.dart              # punto de entrada
      lib/{reglas,estado,servidor_http}.dart
      test/servidor_test.dart
    firestore.rules, reglas/       # reglas de la base de datos y sus pruebas
    docs/ESPEC.md                  # especificación y decisiones de diseño

## Ejecutar

Cliente:

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d chrome
    flutter build web
    sh tool/apk.sh                          # APK de Android (docs/contexto/android.md)

Servidor (**aún sin implementar**; comandos previstos):

    cd server
    dart pub get
    dart analyze
    dart test
    dart run bin/server.dart 8080

Variables de entorno del servidor: `PUERTO` (por defecto `8080`) y
`NUMINA_DATA` (por defecto `data/estado.json`). El cliente apunta a
`http://localhost:8080` salvo que se defina `NUMINA_URL` en tiempo de
compilación (`--dart-define=NUMINA_URL=...`).

## Pruebas

    sh tool/validar.sh                      # análisis y pruebas
    git config core.hooksPath .githooks     # activa la validación antes de cada push

118 pruebas del cliente. GitHub Actions repite la validación en cada push y pull
request. Detalle en [docs/contexto/pruebas-y-ci.md](docs/contexto/pruebas-y-ci.md).

## Contexto del proyecto

Arquitectura, modelos de datos, pruebas y auditoría:
[docs/contexto/](docs/contexto/README.md).
