import 'dart:async';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/widgets.dart';
import '../efectos.dart';
import '../ayuda.dart';
import '../tienda.dart';
import 'sudoku_motor.dart';

const _claro = Color(0xFFF1EAD8), _oscuro = Color(0xFFE2D7BE);
const _tinta = Color(0xFF23201B), _ambar = Color(0xFFF2B134), _rojo = Color(0xFFC62828);

class SudokuPantalla extends StatefulWidget {
  const SudokuPantalla({
    super.key,
    required this.dificultad,
    required this.nivel,
    this.siguiente,
    this.retoId,
  });
  final Dificultad dificultad;
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;
  @override
  State<SudokuPantalla> createState() => _Estado();
}

class _Estado extends State<SudokuPantalla> {
  late final juego = Sudoku.nivel(widget.dificultad, widget.nivel);
  late final tablero = [...juego.inicial];
  late final Timer reloj;
  int? sel;
  int segundos = 0, errores = 0, ayudas = 0;
  bool get ganado => tablero.join() == juego.solucion.join();

  static const maxAyudas = 3;

  @override
  void initState() {
    super.initState();
    progreso.inicio = DateTime.now();
    reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ganado) setState(() => segundos++);
    });
  }

  @override
  void dispose() {
    reloj.cancel();
    super.dispose();
  }

  void poner(int n) {
    final i = sel;
    if (i == null || ganado || juego.inicial[i] != 0 || tablero[i] == n) return;
    setState(() {
      tablero[i] = n;
      if (n != 0 && n != juego.solucion[i]) errores++;
    });
    if (ganado) {
      reloj.cancel();
      _registrarVictoria();
    }
  }

  Future<void> _registrarVictoria() async {
    if (widget.retoId != null) {
      await progreso.completarReto(widget.retoId!);
    } else {
      await progreso.completar(
          'Sudoku-${widget.dificultad.name}', widget.nivel);
    }
    if (mounted) _final();
  }

  void pista() {
    final i = sel;
    if (i == null ||
        ayudas >= maxAyudas ||
        juego.inicial[i] != 0 ||
        tablero[i] == juego.solucion[i]) {
      return;
    }
    ayudas++;
    poner(juego.solucion[i]);
  }

  void _final() => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            MedallaResultado(true),
            const SizedBox(height: 16),
            Text(widget.retoId != null
                ? '¡Reto superado!'
                : '¡Tablero resuelto!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
            const SizedBox(height: 8),
            Text('Tiempo $_tiempo  ·  Errores: $errores\n'
                'Puntos ${puntuar(widget.dificultad, segundos, errores, ayudas)}',
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            ChipDato(Icons.bolt_rounded,
                widget.retoId != null ? '+60 XP (1.ª vez)' : '+${progreso.ultimaXp} XP', TemaApp.oro),
            const SizedBox(height: 16),
            if (widget.siguiente != null) ...[
              Boton(
                  widget.retoId != null
                      ? 'Siguiente reto'
                      : 'Siguiente nivel', () {
                    Navigator.pop(c);
                    widget.siguiente!();
                  },
                  icono: Icons.arrow_forward_rounded,
                  estilo: EstiloBoton.primario,
                  expandido: true),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(c);
                    Navigator.pop(context);
                  },
                  child: const Text('Volver'),
                ),
              ),
            ] else
              Boton('Cerrar', () => Navigator.pop(c),
                  estilo: EstiloBoton.primario),
          ]),
        ),
      );

  String get _tiempo =>
      '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';

  Widget _casilla(int i) {
    final f = i ~/ 9, c = i % 9, v = tablero[i];
    final mal = v != 0 && v != juego.solucion[i];
    var fondo = (f ~/ 3 + c ~/ 3).isEven ? _claro : _oscuro;
    // Con un tablero comprado se usan sus colores, aclarados para leer bien.
    final comprado = tableroEquipado('Sudoku');
    if (comprado != 'verde') {
      final (a, b) = coloresTableroPara('Sudoku');
      fondo = Color.lerp((f ~/ 3 + c ~/ 3).isEven ? a : b, Colors.white, .55)!;
    }
    final s = sel;
    if (s != null && (s ~/ 9 == f || s % 9 == c)) {
      fondo = Color.lerp(fondo, _ambar, .18)!;
    }
    if (s != null && v != 0 && tablero[s] == v) fondo = const Color(0xFFF7D58A);
    if (s == i) fondo = _ambar;
    final bordeDer = c == 8 ? 0.0 : (c + 1) % 3 == 0 ? 2.0 : 0.5;
    final bordeInf = f == 8 ? 0.0 : (f + 1) % 3 == 0 ? 2.0 : 0.5;
    return GestureDetector(
      onTap: () => setState(() => sel = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: fondo,
          border: Border(
            right: BorderSide(color: Colors.black26, width: bordeDer),
            bottom: BorderSide(color: Colors.black26, width: bordeInf),
          ),
        ),
        alignment: Alignment.center,
        child: mal
            ? sacudida(_numero(i, v, mal), clave: ValueKey(v))
            : rebote(v, _numero(i, v, mal)),
      ),
    );
  }

  Widget _numero(int i, int v, bool mal) => FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(v == 0 ? ' ' : '$v',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight:
                        juego.inicial[i] != 0 ? FontWeight.w800 : FontWeight.w500,
                    color: mal ? _rojo : _tinta)),
          ),
      );

  @override
  Widget build(BuildContext context) {
    final grilla = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: _tinta,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            crossAxisCount: 9,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(81, _casilla),
          ),
        ),
      ),
    );
    final panel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarraNivel('Sudoku-${widget.dificultad.name}', widget.nivel,
            color: widget.dificultad == Dificultad.facil
                ? TemaApp.acento
                : widget.dificultad == Dificultad.media
                    ? TemaApp.azul
                    : TemaApp.rojo),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: ChipDato(Icons.timer_rounded, _tiempo, TemaApp.acentoClaro)),
          const SizedBox(width: 8),
          Expanded(
              child: ChipDato(Icons.error_outline_rounded, '$errores errores',
                  TemaApp.rojo)),
        ]),
        const SizedBox(height: 16),
        Text('Elige una casilla y un número',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (var n = 1; n <= 9; n++)
            BotonTactil(
              tamano: 46,
              radio: 13,
              onPressed: () => poner(n),
              child: Text('$n',
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800)),
            ),
        ]),
        const SizedBox(height: 10),
        Wrap(children: [
          Boton('Borrar', () => poner(0), icono: Icons.backspace_outlined),
          Boton(ayudas >= maxAyudas
              ? 'Pistas agotadas'
              : 'Pista (${maxAyudas - ayudas})', pista,
              icono: Icons.lightbulb_outline,
              estilo: EstiloBoton.primario),
        ]),
      ],
    );
    return Scaffold(
      appBar: AppBar(
          title: Text('Sudoku ${widget.dificultad.nombre}, nivel ${widget.nivel}'),
          actions: const [Ayuda('Sudoku')]),
      body: LayoutBuilder(
        builder: (_, m) => m.maxWidth > 820
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(child: grilla),
                    const SizedBox(width: 24),
                    SizedBox(width: 300, child: panel),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(children: [grilla, const SizedBox(height: 18), panel]),
              ),
      ),
    );
  }
}
