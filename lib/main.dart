import 'dart:async';
import 'package:flutter/material.dart';
import 'theme.dart';
import 'src/barra.dart';
import 'src/tienda.dart';
import 'src/efectos.dart';
import 'src/progreso.dart';
import 'src/desbloqueos.dart';
import 'src/servicio.dart';
import 'src/comunidad.dart';
import 'src/cuenta.dart';
import 'src/cuenta_firebase.dart';
import 'src/pantalla_cuenta.dart';
import 'src/ganar_monedas.dart';
import 'src/widgets.dart';
import 'src/retos.dart';
import 'src/juegos/sudoku_pantalla.dart';
import 'src/juegos/sudoku_motor.dart';
import 'src/juegos/hanoi.dart';
import 'src/juegos/calculo.dart';
import 'src/juegos/memoria.dart';
import 'src/juegos/mastermind.dart';
import 'src/juegos/juego2048.dart';
import 'src/juegos/ajedrez.dart';
import 'src/juegos/nerdle.dart';
import 'src/juegos/nerdle_motor.dart';
import 'src/juegos/secuencias.dart';
import 'src/juegos/acertijos.dart';
import 'src/juegos/kenken.dart';
import 'src/juegos/rejillas.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await progreso.cargar();
  await servicio.iniciar();
  runApp(const App());
  // Sin esperar: la app debe abrir igual sin internet o sin Firebase.
  unawaited(cuenta.iniciar(crearProveedorFirebase));
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Númina',
        debugShowCheckedModeBanner: false,
        theme: temaDe(Brightness.light),
        darkTheme: temaDe(Brightness.dark),
        themeMode: ThemeMode.dark,
        home: const Inicio(),
      );
}

class _JuegoDef {
  const _JuegoDef({
    required this.nombre,
    required this.icono,
    required this.color,
    required this.descripcion,
    required this.disponible,
  });

  final String nombre;
  final IconData icono;
  final Color color;
  final String descripcion;
  final bool disponible;
}

const _juegos = <_JuegoDef>[
  _JuegoDef(
      nombre: 'Sudoku', icono: Icons.emoji_events_rounded,
      color: TemaApp.acento, descripcion: 'Lógica y concentración',
      disponible: true),
  _JuegoDef(
      nombre: 'Ecuación', icono: Icons.calculate_outlined,
      color: TemaApp.acentoClaro, descripcion: 'Deduce la ecuación oculta',
      disponible: true),
  _JuegoDef(
      nombre: 'Ajedrez', icono: Icons.castle_rounded,
      color: TemaApp.oro, descripcion: 'Bots y retos tácticos',
      disponible: true),
  _JuegoDef(
      nombre: '2048', icono: Icons.grid_3x3_rounded,
      color: TemaApp.azul, descripcion: 'Números y estrategia',
      disponible: true),
  _JuegoDef(
      nombre: 'Torres de Hanoi', icono: Icons.layers_rounded,
      color: TemaApp.violeta, descripcion: 'Planificación secuencial',
      disponible: true),
  _JuegoDef(
      nombre: 'Cálculo mental', icono: Icons.add_circle_outline_rounded,
      color: TemaApp.acentoClaro, descripcion: 'Agilidad numérica',
      disponible: true),
  _JuegoDef(
      nombre: 'Mastermind', icono: Icons.key_rounded,
      color: TemaApp.rojo, descripcion: 'Deducción de códigos',
      disponible: true),
  _JuegoDef(
      nombre: 'Memoria numérica', icono: Icons.psychology_alt_rounded,
      color: TemaApp.azul, descripcion: 'Retención y atención',
      disponible: true),
  _JuegoDef(
      nombre: 'Kakuro', icono: Icons.local_offer_rounded,
      color: TemaApp.rojo, descripcion: 'Sumas cruzadas',
      disponible: true),
  _JuegoDef(
      nombre: 'Nonogram', icono: Icons.grid_on_rounded,
      color: TemaApp.azul, descripcion: 'Pintar por números',
      disponible: true),
  _JuegoDef(
      nombre: 'KenKen', icono: Icons.exposure_plus_1_rounded,
      color: TemaApp.azul, descripcion: 'Operaciones en rejilla',
      disponible: true),
  _JuegoDef(
      nombre: 'Crucigramas matemáticos', icono: Icons.assignment_rounded,
      color: TemaApp.acento, descripcion: 'Operaciones cruzadas',
      disponible: true),
  _JuegoDef(
      nombre: 'Secuencias y patrones', icono: Icons.timeline_rounded,
      color: TemaApp.violeta, descripcion: 'Razonamiento inductivo',
      disponible: true),
  _JuegoDef(
      nombre: 'Acertijos matemáticos', icono: Icons.lightbulb_rounded,
      color: TemaApp.oro, descripcion: 'Retos ingeniosos',
      disponible: true),
];

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioEstado();
}

class _InicioEstado extends State<Inicio> {
  int seccion = 0;
  String filtro = 'Todos';
  String filtroReto = 'Todos';
  Reto? ultimoAleatorio;

  void _elegir(int i) => setState(() => seccion = i);

  /// Abre un nivel concreto de un juego; `siguiente` encadena el nivel siguiente.
  /// Dos caminos al pulsar Ajedrez: partida contra bot o puzzles.
  void _elegirAjedrez() => showModalBottomSheet<void>(
        context: context,
        builder: (hoja) {
          Widget opcion(String titulo, String detalle, IconData icono,
                  VoidCallback accion) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(76)),
                  onPressed: () {
                    Navigator.pop(hoja);
                    accion();
                  },
                  icon: Icon(icono, size: 32),
                  label: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(titulo,
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w800)),
                    Text(detalle, style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              );
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                opcion(
                    'Jugar con bots',
                    'Partida completa contra la máquina',
                    Icons.smart_toy_rounded,
                    () => _abrirJuego('Ajedrez',
                        nivel: progreso.nivel('Ajedrez'))),
                opcion('Puzzles de ajedrez', 'Resuelve jaques mate',
                    Icons.extension_rounded, () {
                  setState(() => filtroReto = 'Ajedrez');
                  _elegir(2);
                }),
              ]),
            ),
          );
        },
      );

  void _abrirJuego(String nombre, {int? nivel, bool reemplazar = false}) {
    if (!progreso.juegoDesbloqueado(nombre)) {
      mostrarDesbloqueoJuego(context, nombre);
      return;
    }
    if (nombre == 'Ajedrez' && nivel == null) {
      _elegirAjedrez();
      return;
    }
    progreso.retoPendiente = null;
    if (nombre == 'Sudoku') {
      _abrirSudoku();
      return;
    }
    final n = (nivel ?? progreso.nivel(nombre)).clamp(1, Progreso.maxNivel);
    final siguiente = n < Progreso.maxNivel
        ? () => _abrirJuego(nombre, nivel: n + 1, reemplazar: true)
        : null;
    final Widget pantalla = switch (nombre) {
      'Ajedrez' => AjedrezPantalla(n,
          nivelBot: botParaNivel(n), siguiente: siguiente),
      'Ecuación' => NerdlePantalla(nivel: n, siguiente: siguiente),
      '2048' => Juego2048(n, siguiente: siguiente),
      'Torres de Hanoi' => Hanoi(n, siguiente: siguiente),
      'Cálculo mental' => Calculo(n, siguiente: siguiente),
      'Mastermind' => Mastermind(n, siguiente: siguiente),
      'Memoria numérica' => Memoria(n, siguiente: siguiente),
      'Secuencias y patrones' => Secuencias(n, siguiente: siguiente),
      'Kakuro' => Kakuro(n, siguiente: siguiente),
      'Nonogram' => Nonogram(n, siguiente: siguiente),
      'Crucigramas matemáticos' => Crucigrama(n, siguiente: siguiente),
      'KenKen' => KenKen(n, siguiente: siguiente),
      'Acertijos matemáticos' => Acertijos(n, siguiente: siguiente),
      _ => const SizedBox.shrink(),
    };
    final propia = nombre == 'Ajedrez' || nombre == 'Ecuación';
    final ruta = MaterialPageRoute<void>(
      builder: (_) => propia
          ? pantalla
          : Marco(titulo: '$nombre · Nivel $n', child: pantalla),
    );
    if (reemplazar) {
      Navigator.pushReplacement(context, ruta);
    } else {
      Navigator.push(context, ruta);
    }
  }

  /// Partida libre contra un bot concreto desde el centro de retos.
  void _abrirBot(NivelBot n) {
    progreso.retoPendiente = null;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => AjedrezPantalla(1, nivelBot: n)),
    );
  }

  void _abrirSudoku() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (hoja) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (ctx, control) => SafeArea(
            child: SingleChildScrollView(
              controller: control,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Elige la dificultad',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text(
                        '20 niveles por dificultad. Cada tablero tiene una única solución.'),
                    const SizedBox(height: 18),
                    for (final d in Dificultad.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TarjetaJuego(
                          nombre:
                              '${d.nombre}, nivel ${progreso.nivel('Sudoku-${d.name}')}',
                          icono: Icons.numbers_rounded,
                          color: d == Dificultad.facil
                              ? TemaApp.acento
                              : d == Dificultad.media
                                  ? TemaApp.azul
                                  : TemaApp.rojo,
                          subtitulo: 'Sudoku ${d.nombre}',
                          disponible: true,
                          nivel: progreso.nivel('Sudoku-${d.name}'),
                          onTap: () {
                            Navigator.pop(hoja);
                            _abrirSudokuNivel(d,
                                progreso.nivel('Sudoku-${d.name}'));
                          },
                        ),
                      ),
                  ]),
            ),
          ),
        ),
      );

  void _abrirSudokuNivel(Dificultad d, int n, {bool reemplazar = false}) {
    final nivel = n.clamp(1, Progreso.maxNivel);
    final siguiente = nivel < Progreso.maxNivel
        ? () => _abrirSudokuNivel(d, nivel + 1, reemplazar: true)
        : null;
    final ruta = MaterialPageRoute<void>(
      builder: (_) =>
          SudokuPantalla(dificultad: d, nivel: nivel, siguiente: siguiente),
    );
    if (reemplazar) {
      Navigator.pushReplacement(context, ruta);
    } else {
      Navigator.push(context, ruta);
    }
  }

  /// Abre un reto de cualquier juego, encadenando el siguiente si lo hay.
  void _abrirReto(Reto reto,
      {VoidCallback? siguiente, String? titulo}) {
    if (!progreso.juegoDesbloqueado(reto.juego)) {
      mostrarDesbloqueoJuego(context, reto.juego);
      return;
    }
    // En estos juegos el reto es un nivel concreto: se anota al ganarlo.
    const porNivel = {
      'Kakuro',
      'Nonogram',
      'KenKen',
      'Crucigramas matemáticos',
      'Secuencias y patrones',
      'Acertijos matemáticos',
    };
    progreso.retoPendiente = porNivel.contains(reto.juego) ? reto.id : null;
    final Widget pantalla = switch (reto.juego) {
      'Kakuro' => Kakuro(reto.datos['nivel'] as int, siguiente: siguiente),
      'Nonogram' => Nonogram(reto.datos['nivel'] as int, siguiente: siguiente),
      'KenKen' => KenKen(reto.datos['nivel'] as int, siguiente: siguiente),
      'Crucigramas matemáticos' =>
        Crucigrama(reto.datos['nivel'] as int, siguiente: siguiente),
      'Secuencias y patrones' =>
        Secuencias(reto.datos['nivel'] as int, siguiente: siguiente),
      'Acertijos matemáticos' =>
        Acertijos(reto.datos['nivel'] as int, siguiente: siguiente),
      'Ajedrez' => AjedrezPantalla(1,
          reto: reto.datos['reto'] as RetoAjedrez,
          retoId: reto.id,
          siguienteReto: siguiente),
      'Ecuación' => NerdlePantalla(
          nivel: 1,
          reto: reto.datos['reto'] as RetoEcuacion,
          retoId: reto.id,
          siguiente: siguiente),
      'Sudoku' => SudokuPantalla(
          dificultad:
              Dificultad.values.byName(reto.datos['dificultad'] as String),
          nivel: reto.datos['nivel'] as int,
          retoId: reto.id,
          siguiente: siguiente),
      '2048' => Juego2048(1,
          retoId: reto.id,
          metaFija: reto.datos['meta'] as int?,
          limiteMovimientos: reto.datos['limite'] as int?,
          siguiente: siguiente),
      'Torres de Hanoi' => Hanoi(1,
          retoId: reto.id,
          discosFijos: reto.datos['discos'] as int?,
          limiteMovimientos: reto.datos['limite'] as int?,
          siguiente: siguiente),
      'Cálculo mental' => Calculo(reto.datos['nivel'] as int,
          retoId: reto.id, siguiente: siguiente),
      'Mastermind' => Mastermind(reto.datos['nivel'] as int,
          retoId: reto.id,
          secretoFijo: (reto.datos['secreto'] as List).cast<int>(),
          intentosFijos: reto.datos['intentos'] as int?,
          siguiente: siguiente),
      'Memoria numérica' => Memoria(1,
          retoId: reto.id,
          secuenciaFija: reto.datos['secuencia'] as String?,
          segundosFijos: reto.datos['segundos'] as int?,
          siguiente: siguiente),
      _ => const SizedBox.shrink(),
    };
    final propria = reto.juego == 'Ajedrez' ||
        reto.juego == 'Ecuación' ||
        reto.juego == 'Sudoku';
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => propria
            ? pantalla
            : Marco(
                titulo: titulo ?? 'Reto · ${reto.titulo}', child: pantalla),
      ),
    );
  }

  /// Abre el reto [i] y encadena el resto de la lista.
  void _abrirRetoDeLista(List<Reto> lista, int i) => _abrirReto(
        lista[i],
        siguiente: i + 1 < lista.length
            ? () => _abrirRetoDeLista(lista, i + 1)
            : null,
      );

  Future<void> _abrirRetoAleatorio() async {
    if (!progreso.aleatorioDesbloqueado) {
      if (!mounted) return;
      mostrarDesbloqueoAleatorio(context);
      return;
    }
    if (!await progreso.pagarAzar()) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('No te alcanzan las monedas'),
          content: Text(
              'Un juego al azar cuesta ${Progreso.precioAzar} monedas y tienes ${progreso.monedas}. Supera niveles o retos para ganar más.'),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Entendido')),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    final reto = retoAleatorio(
        excluir: ultimoAleatorio, disponible: progreso.juegoDesbloqueado);
    ultimoAleatorio = reto;
    _abrirReto(
      reto,
      titulo: 'Reto aleatorio · ${reto.juego}',
      siguiente: _abrirRetoAleatorio,
    );
  }

  Future<String?> _pedirNombre() async {
    final control = TextEditingController(text: progreso.nombreJugador);
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tu nombre en la comunidad'),
        content: TextField(
          controller: control,
          maxLength: 24,
          decoration: const InputDecoration(
              hintText: 'Nombre visible en el Top mundial'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, control.text.trim()),
              child: const Text('Guardar')),
        ],
      ),
    );
  }

  Widget _stat(String titulo, String valor, IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: TemaApp.degradadoTarjeta,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TemaApp.borde),
        boxShadow: [
          const BoxShadow(
              color: Color(0x2B000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icono, color: color, size: 30),
        const SizedBox(height: 4),
        Text(valor,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: TemaApp.texto)),
        Text(titulo, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }

  Widget _hero() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: TemaApp.degradadoHero,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TemaApp.acentoClaro.withValues(alpha: 0.42)),
        boxShadow: [
          BoxShadow(
              color: TemaApp.acento.withValues(alpha: 0.18),
              blurRadius: 28,
              spreadRadius: -6,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 252,
            child: CustomPaint(painter: Damero(.09)),
          ),
          Positioned(
            right: 28,
            top: 20,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  TemaApp.acentoClaro.withValues(alpha: 0.24),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Etiqueta('14 JUEGOS · 20 NIVELES CADA UNO',
                    color: TemaApp.acentoClaro),
                const SizedBox(height: 15),
                Text('Entrena tu mente\ncada día',
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: const Text(
                    'Sudoku, Ecuación, ajedrez con bots, lógica y '
                    'memoria. Sube de nivel y supera retos de todos los juegos.',
                    style: TextStyle(color: TemaApp.textoSec, fontSize: 14.5),
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  Boton('Explorar juegos', () => _elegir(1),
                      icono: Icons.play_arrow_rounded,
                      estilo: EstiloBoton.primario),
                  Boton('Retos aleatorios', () {
                    if (!progreso.aleatorioDesbloqueado) {
                      mostrarDesbloqueoAleatorio(context);
                      return;
                    }
                    _elegir(2);
                    setState(() => filtroReto = 'Aleatorio');
                  },
                      icono: Icons.shuffle_rounded,
                      color: TemaApp.acentoClaro,
                      estilo: EstiloBoton.contorno),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mosaico(_JuegoDef j, Color c) {
    final libre = progreso.juegoDesbloqueado(j.nombre);
    return Material(
        color: Color.lerp(c, TemaApp.fondoProfundo, libre ? .18 : .55),
        elevation: libre ? 6 : 2,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _abrirJuego(j.nombre),
          child: Stack(children: [
            Positioned(
                right: -16,
                top: -12,
                child: Icon(j.icono,
                    size: 96, color: Colors.white.withValues(alpha: .18))),
            if (!libre)
              Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.lock_rounded,
                        size: 16, color: TemaApp.oro),
                  )),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(j.icono,
                        size: 36,
                        color: libre ? Colors.white : Colors.white70),
                    const Spacer(),
                    Text(j.nombre,
                        maxLines: 2,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    Text(
                        libre
                            ? 'Nivel ${progreso.nivel(j.nombre)}'
                            : '🔒 🪙 ${progreso.precioJuego(j.nombre)} o anuncio',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                  ]),
            ),
          ]),
        ),
      );
  }

  Widget _inicio() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          height: 72,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: TemaApp.oro,
                foregroundColor: Colors.black),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute<void>(builder: (_) => const GanarMonedas())),
            icon: const Icon(Icons.ondemand_video_rounded, size: 34),
            label: const Text('Gana monedas viendo anuncios',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 16),
        _hero(),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (_, c) {
            const cols = 3;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: c.maxWidth >= 640 ? 2.1 : 1.0,
              children: [
                _stat('Nivel', '${progreso.xp ~/ 100 + 1}',
                    Icons.military_tech_rounded, TemaApp.acento),
                _stat('XP total', '${progreso.xp}',
                    Icons.bolt_rounded, TemaApp.oro),
                _stat('Retos', '${progreso.retosCompletados.length}/${todosLosRetos.length}',
                    Icons.emoji_events_rounded, TemaApp.violeta),
              ],
            );
          },
        ),
        const SizedBox(height: 26),
        TituloSeccion('Elige tu juego', accion: 'Ver todos',
            onAccion: () => _elegir(1)),
        const SizedBox(height: 8),
        GridView.extent(
          maxCrossAxisExtent: 170,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          children: [
            for (final j in _juegos.where((j) => j.disponible))
              entrada(_mosaico(j, j.color)),
          ],
        ),
        const SizedBox(height: 16),
        TituloSeccion('Desafío sorpresa', accion: 'Ver retos',
            onAccion: () => _elegir(2)),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: TemaApp.degradadoVerde,
            borderRadius: BorderRadius.circular(20),
            boxShadow: TemaApp.sombraDe(TemaApp.acento, blur: 20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.shuffle_rounded,
                      color: Colors.black, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Reto aleatorio de juego aleatorio',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                ),
              ]),
              const SizedBox(height: 8),
              Text('Cada partida elige un juego y un reto distintos '
                  'de los juegos con retos.',
                  style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.78),
                      fontSize: 13)),
              const SizedBox(height: 14),
              Boton(
                  progreso.aleatorioDesbloqueado
                      ? 'Ir al modo aleatorio'
                      : 'Desbloquear con un anuncio',
                  () {
                    if (!progreso.aleatorioDesbloqueado) {
                      mostrarDesbloqueoAleatorio(context);
                      return;
                    }
                    _elegir(2);
                    setState(() => filtroReto = 'Aleatorio');
                  },
                  icono: progreso.aleatorioDesbloqueado
                      ? Icons.bolt_rounded
                      : Icons.play_circle_filled_rounded,
                  estilo: EstiloBoton.oscuro),
            ],
          ),
        ),
      ],
    );
  }

  Widget _catalogo() {
    final filtrados = _juegos.where((j) {
      if (filtro == 'Disponibles') return progreso.juegoDesbloqueado(j.nombre);
      if (filtro == 'Bloqueados') return !progreso.juegoDesbloqueado(j.nombre);
      return true;
    }).toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Catálogo de juegos',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('${_juegos.where((j) => progreso.juegoDesbloqueado(j.nombre)).length} '
            'de ${_juegos.length} juegos desbloqueados · 20 niveles por juego',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        Wrap(spacing: 8, children: [
          for (final f in const ['Todos', 'Disponibles', 'Bloqueados'])
            ChoiceChip(
              label: Text(f),
              selected: filtro == f,
              onSelected: (_) => setState(() => filtro = f),
              side: BorderSide(
                  color: filtro == f ? TemaApp.acento : TemaApp.borde),
              labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: filtro == f
                      ? TemaApp.acentoClaro
                      : TemaApp.textoSec),
            ),
        ]),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (_, c) {
          final cols = c.maxWidth >= 820 ? 2 : 1;
          final ancho = (c.maxWidth - (cols - 1) * 12) / cols;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final j in filtrados)
                SizedBox(
                  width: ancho,
                  child: TarjetaJuego(
                    nombre: j.nombre,
                    icono: j.icono,
                    color: j.color,
                    subtitulo: j.descripcion,
                    disponible: true,
                    desbloqueado: progreso.juegoDesbloqueado(j.nombre),
                    precio: progreso.precioJuego(j.nombre),
                    nivel: progreso.nivel(j.nombre),
                    onTap: () => _abrirJuego(j.nombre),
                    onDesbloquear: () =>
                        mostrarDesbloqueoJuego(context, j.nombre),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _filtroRetos() => SizedBox(
        height: 46,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 2 + juegosConRetos.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final nombre = i == 0
                ? 'Todos'
                : i == 1
                    ? 'Aleatorio'
                    : juegosConRetos[i - 2];
            final activo = filtroReto == nombre;
            return ChoiceChip(
              avatar: Icon(
                  i == 1 ? Icons.shuffle_rounded : iconoJuego(nombre),
                  size: 16,
                  color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
              label: Text(nombre),
              selected: activo,
              onSelected: (_) => setState(() => filtroReto = nombre),
              side: BorderSide(
                  color: activo
                      ? TemaApp.acentoClaro.withValues(alpha: 0.75)
                      : TemaApp.borde,
                  width: activo ? 1.5 : 1),
              labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
            );
          },
        ),
      );

  Widget _modoAleatorio() => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: TemaApp.degradadoHero,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: TemaApp.acentoClaro.withValues(alpha: 0.5)),
          boxShadow: TemaApp.sombraDe(TemaApp.acento, blur: 26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: TemaApp.degradadoVerde,
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.shuffle_rounded,
                    color: Colors.black, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reto sorpresa',
                        style: TextStyle(
                            color: TemaApp.texto,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    Text('Juegos y desafíos aleatorios',
                        style: TextStyle(
                            color: TemaApp.textoSec, fontSize: 13)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 16),
            const Text(
              'Cada vez se elige al azar un juego con retos y uno '
              'de sus retos: mates, ecuaciones, Sudoku, 2048, Hanoi, cálculo, '
              'códigos o memoria. Al superarlo puedes pasar a otro reto '
              'aleatorio sin repetir el anterior.',
              style: TextStyle(color: TemaApp.textoSec, fontSize: 13.5),
            ),
            const SizedBox(height: 18),
            Boton(
                progreso.aleatorioDesbloqueado
                    ? (progreso.azarGratis
                        ? '¡Jugar reto aleatorio gratis!'
                        : '¡Jugar reto aleatorio · 🪙 ${Progreso.precioAzar}!')
                    : 'Ver anuncio y desbloquear',
                _abrirRetoAleatorio,
                icono: progreso.aleatorioDesbloqueado
                    ? Icons.play_arrow_rounded
                    : Icons.play_circle_filled_rounded,
                estilo: EstiloBoton.primario,
                expandido: true),
          ],
        ),
      );

  Widget _retos() {
    final lista = retosDe(filtroReto);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          Expanded(
            child: Text('Centro de retos',
                style: Theme.of(context).textTheme.headlineMedium),
          ),
          ChipDato(Icons.emoji_events_rounded,
              '${progreso.retosCompletados.length}/${todosLosRetos.length}',
              TemaApp.oro),
        ]),
        const SizedBox(height: 6),
        const Text('Filtra por juego o juega un desafío sorpresa al azar.'),
        const SizedBox(height: 16),
        _filtroRetos(),
        const SizedBox(height: 18),
        if (filtroReto == 'Aleatorio') ...[
          Text(
              progreso.azarGratis
                  ? 'Hoy tienes 1 partida al azar gratis'
                  : 'Cada partida al azar cuesta ${Progreso.precioAzar} monedas',
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _modoAleatorio(),
          const SizedBox(height: 20),
          const TituloSeccion('Bots de ajedrez'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: TemaApp.degradadoVerde,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Partida contra bot',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Tú juegas con las blancas',
                    style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.7),
                        fontSize: 13)),
                const SizedBox(height: 14),
                Wrap(children: [
                  for (final n in NivelBot.values)
                    Boton('${n.nombre} · ${n.elo}', () => _abrirBot(n),
                        icono: Icons.smart_toy_rounded,
                        estilo: EstiloBoton.oscuro,
                        compacto: true),
                ]),
              ],
            ),
          ),
        ] else ...[
          TituloSeccion(
            filtroReto == 'Todos'
                ? 'Todos los retos (${lista.length})'
                : 'Retos de $filtroReto (${lista.length})',
          ),
          for (var i = 0; i < lista.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TarjetaReto(
                numero: i + 1,
                titulo: lista[i].titulo,
                descripcion: '${lista[i].juego} · ${lista[i].descripcion}',
                dificultad: lista[i].dificultad,
                icono: iconoJuego(lista[i].juego),
                color: colorJuego(lista[i].juego),
                completado: progreso.retoCompletado(lista[i].id),
                desbloqueado:
                    progreso.juegoDesbloqueado(lista[i].juego),
                precio: progreso.precioJuego(lista[i].juego),
                onResolver: () => _abrirRetoDeLista(lista, i),
              ),
            ),
          const SizedBox(height: 12),
          const TituloSeccion('Partida contra bot'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: TemaApp.degradadoVerde,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ajedrez · Bots programados',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Wrap(children: [
                  for (final n in NivelBot.values)
                    Boton('${n.nombre} · ${n.elo}', () => _abrirBot(n),
                        icono: Icons.smart_toy_rounded,
                        estilo: EstiloBoton.oscuro,
                        compacto: true),
                ]),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _comunidad() => const Comunidad();

  Widget _logros() {
    final disponibles = _juegos.where((j) => j.disponible);
    final niveles = [for (final j in disponibles) progreso.nivel(j.nombre)];
    final superados = niveles.fold(0, (s, n) => s + n - 1);
    final probados = niveles.where((n) => n > 1).length;
    final maximo = niveles.fold(1, (a, b) => a > b ? a : b);
    final retos =
        todosLosRetos.where((r) => progreso.retoCompletado(r.id)).length;
    final logros = [
      ('Primer paso', 'Supera 1 nivel', Icons.flag_rounded, superados, 1),
      ('Explorador', 'Avanza en 5 juegos', Icons.explore_rounded, probados, 5),
      ('Constante', 'Supera 25 niveles', Icons.local_fire_department_rounded, superados, 25),
      ('Experto', 'Llega al nivel 10', Icons.military_tech_rounded, maximo, 10),
      ('Retador', 'Completa 5 retos', Icons.bolt_rounded, retos, 5),
      ('Rápido', 'Gana 5 partidas en menos de 1 min', Icons.timer_rounded, progreso.rapidas, 5),
      ('Relámpago', 'Gana en menos de 20 s', Icons.flash_on_rounded, progreso.relampago, 1),
      ('Leyenda', 'Consigue 2000 XP', Icons.emoji_events_rounded, progreso.xp, 2000),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Trofeos', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final (nombre, meta, icono, valor, total) in logros)
          Container(
            width: 150,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: TemaApp.superficie,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: valor >= total ? TemaApp.oro : TemaApp.borde, width: 2),
            ),
            child: Column(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    valor >= total ? TemaApp.oro : TemaApp.superficie2,
                child: Icon(icono,
                    size: 30,
                    color: valor >= total ? Colors.black87 : TemaApp.textoSec),
              ),
              const SizedBox(height: 8),
              Text(nombre, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(meta,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: (valor / total).clamp(0.0, 1.0)),
            ]),
          ),
      ]),
    ]);
  }

  Widget _perfil() {
    final nivel = progreso.xp ~/ 100 + 1;
    final progresoNivel = (progreso.xp % 100) / 100;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Tu perfil', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        _logros(),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: cuenta,
          builder: (context, _) {
            if (!cuenta.disponible) return const SizedBox.shrink();
            final u = cuenta.usuario;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                tileColor: TemaApp.superficie,
                leading: const Icon(Icons.account_circle_rounded,
                    color: TemaApp.acentoClaro),
                title: Text(u == null ? 'Iniciar sesión' : 'Tu cuenta'),
                subtitle: Text(u == null
                    ? 'Opcional, con Google o correo'
                    : u.correo ?? 'Sesión iniciada'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const PantallaCuenta())),
              ),
            );
          },
        ),
        Boton(
            'Abrir la tienda',
            () => Navigator.push(context,
                MaterialPageRoute<void>(builder: (_) => const Tienda())),
            icono: Icons.storefront_rounded),
        const SizedBox(height: 12),
        Boton(
            'Gana monedas con anuncios',
            () => Navigator.push(context,
                MaterialPageRoute<void>(builder: (_) => const GanarMonedas())),
            icono: Icons.ad_units_rounded,
            estilo: EstiloBoton.contorno),
        const SizedBox(height: 12),
        ListTile(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          tileColor: TemaApp.superficie,
          leading: const Icon(Icons.badge_rounded, color: TemaApp.acentoClaro),
          title: Text('Nombre en el Top mundial: ${progreso.nombreJugador}'),
          subtitle: Text(servicio.enLinea
              ? 'Cuenta anónima conectada · ELO '
                  '${servicio.cuenta?['elo'] ?? 1200}'
              : 'Cuenta anónima local (sin servidor)'),
          onTap: () async {
            final nombre = await _pedirNombre();
            if (nombre != null && nombre.isNotEmpty) {
              await progreso.ponerNombre(nombre);
              servicio.sincronizar();
            }
          },
        ),
        const SizedBox(height: 12),
        Text('Mis monedas', style: Theme.of(context).textTheme.titleLarge),
        Text('Ganadas hoy: ${progreso.ganadoHoy} de ${Progreso.topeDiario}'),
        for (final m in progreso.movimientos.take(8))
          Text(m, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: TemaApp.degradadoVerde,
                  shape: BoxShape.circle,
                  boxShadow: TemaApp.sombraDe(TemaApp.acento, blur: 24),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: TemaApp.superficie,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.psychology_rounded,
                      size: 40, color: TemaApp.acentoClaro),
                ),
              ),
              const SizedBox(height: 12),
              Text('Jugador · Nivel $nivel',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progresoNivel,
                  minHeight: 10,
                  backgroundColor: TemaApp.superficie3,
                  valueColor:
                      const AlwaysStoppedAnimation(TemaApp.acento),
                ),
              ),
              const SizedBox(height: 8),
              Text('${progreso.xp % 100} / 100 XP para el nivel ${nivel + 1}',
                  style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (_, c) {
          final cols = c.maxWidth >= 600 ? 2 : 1;
          return GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _stat('XP', '${progreso.xp}', Icons.bolt_rounded, TemaApp.oro),
              _stat('Monedas', '${progreso.monedas}',
                  Icons.monetization_on_rounded, TemaApp.oro),
            ],
          );
        }),
        const SizedBox(height: 24),
        const TituloSeccion('Niveles por juego'),
        for (final j in _juegos)
          if (j.disponible)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TarjetaJuego(
                nombre: j.nombre,
                icono: j.icono,
                color: j.color,
                subtitulo:
                    '${progreso.rango(j.nombre)} · Nivel ${progreso.nivel(j.nombre)}/${Progreso.maxNivel}',
                disponible: true,
                nivel: progreso.nivel(j.nombre),
                onTap: () => _abrirJuego(j.nombre),
              ),
            ),
      ],
    );
  }

  Widget _contenido() {
    switch (seccion) {
      case 0:
        return _inicio();
      case 1:
        return _catalogo();
      case 2:
        return _retos();
      case 3:
        return _comunidad();
      case 4:
        return _perfil();
      default:
        return _inicio();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([progreso, servicio]),
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            BarraSuperior(onPerfil: () => _elegir(4)),
            Expanded(
                child: entrada(_contenido(), clave: ValueKey(seccion))),
            if (seccion == 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: () => _elegir(1),
                    child: const Text('Jugar',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
          ]),
        ),
        bottomNavigationBar:
            BarraInferior(seccion: seccion, onSeleccionar: _elegir),
      ),
    );
  }
}
