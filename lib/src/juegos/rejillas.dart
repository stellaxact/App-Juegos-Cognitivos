import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets.dart';

const _tinta = Color(0xFF26231F), _papel = Color(0xFFF6F1E4);
const _marca = Color(0xFFF7C948);

Widget _celda(String t,
        {Color fondo = _papel, Color color = _tinta, VoidCallback? tocar,
        double ancho = 40, double letra = 18}) =>
    GestureDetector(
      onTap: tocar,
      child: Container(
        width: ancho,
        height: 40,
        margin: const EdgeInsets.all(1),
        alignment: Alignment.center,
        color: fondo,
        child: Text(t,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: color, fontSize: letra, fontWeight: FontWeight.w800)),
      ),
    );

Widget _tablero(String juego, int nivel, List<List<Widget>> filas,
        [List<Widget> botones = const []]) =>
    Column(children: [
      BarraNivel(juego, nivel),
      const SizedBox(height: 16),
      FittedBox(
          child: Column(children: [
        for (final f in filas) Row(mainAxisSize: MainAxisSize.min, children: f)
      ])),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.center, children: botones),
    ]);

class Nonogram extends StatefulWidget {
  const Nonogram(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<Nonogram> createState() => _NonogramE();
}

class _NonogramE extends State<Nonogram> {
  late final n = widget.nivel <= 7 ? 5 : (widget.nivel <= 14 ? 8 : 10);
  late final azar = Random(widget.nivel * 31);
  late final List<bool> meta =
      List.generate(n * n, (_) => azar.nextDouble() < .58);
  late final List<int> marca = List.filled(n * n, 0); // 1 pintada, 2 equis
  bool fin = false;

  String pistas(Iterable<bool> linea) {
    final grupos = <int>[];
    var seguidas = 0;
    for (final x in [...linea, false]) {
      if (x) {
        seguidas++;
      } else if (seguidas > 0) {
        grupos.add(seguidas);
        seguidas = 0;
      }
    }
    return grupos.isEmpty ? '0' : grupos.join(' ');
  }

  Iterable<bool> fila(List<bool> t, int f) => t.sublist(f * n, f * n + n);
  Iterable<bool> columna(List<bool> t, int c) =>
      [for (var f = 0; f < n; f++) t[f * n + c]];

  void tocar(int i) {
    if (fin) return;
    setState(() => marca[i] = (marca[i] + 1) % 3);
    final mio = [for (final m in marca) m == 1];
    // Vale cualquier dibujo que cumpla todas las pistas.
    for (var k = 0; k < n; k++) {
      if (pistas(fila(mio, k)) != pistas(fila(meta, k)) ||
          pistas(columna(mio, k)) != pistas(columna(meta, k))) {
        return;
      }
    }
    fin = true;
    terminar(context, 'Nonogram', widget.nivel,
        detalle: 'Dibujo completado', onSiguiente: widget.siguiente);
  }

  @override
  Widget build(BuildContext context) => _tablero('Nonogram', widget.nivel, [
        [
          const SizedBox(width: 92),
          for (var c = 0; c < n; c++)
            _celda(pistas(columna(meta, c)).replaceAll(' ', '\n'),
                fondo: _marca, letra: 9),
        ],
        for (var f = 0; f < n; f++)
          [
            _celda(pistas(fila(meta, f)), ancho: 90, fondo: _marca, letra: 14),
            for (var c = 0; c < n; c++)
              _celda(marca[f * n + c] == 2 ? '×' : '',
                  fondo: marca[f * n + c] == 1 ? const Color(0xFF3B6EC4) : _papel,
                  tocar: () => tocar(f * n + c)),
          ],
      ]);
}

class Kakuro extends StatefulWidget {
  const Kakuro(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<Kakuro> createState() => _KakuroE();
}

class _KakuroE extends State<Kakuro> {
  static const formas = [
    ['###', '#..', '#..'],
    ['####', '#..#', '#...', '##..'],
    ['#####', '#..##', '#...#', '##...', '###..'],
  ];
  late final forma = formas[widget.nivel <= 6 ? 0 : (widget.nivel <= 13 ? 1 : 2)];
  late final ancho = forma.length;
  late final blancas = [
    for (var i = 0; i < ancho * ancho; i++)
      if (forma[i ~/ ancho][i % ancho] == '.') i
  ];
  final valores = <int, int>{};
  int? sel;
  bool fin = false;
  late final Map<int, int> solucion = generar();

  /// Casillas blancas seguidas a partir de una negra.
  List<int> tramo(int i, bool horizontal) {
    final r = <int>[];
    var j = i;
    while (horizontal ? j % ancho < ancho - 1 : j + ancho < ancho * ancho) {
      j += horizontal ? 1 : ancho;
      if (!blancas.contains(j)) break;
      r.add(j);
    }
    return r;
  }

  late final tramos = [
    for (var i = 0; i < ancho * ancho; i++)
      if (!blancas.contains(i))
        for (final h in [true, false])
          if (tramo(i, h).isNotEmpty) (i, h, tramo(i, h))
  ];

  Map<int, int> generar() {
    final azar = Random(widget.nivel * 17);
    final s = <int, int>{};
    bool llenar(int k) {
      if (k == blancas.length) return true;
      final i = blancas[k];
      for (final v in List.generate(9, (x) => x + 1)..shuffle(azar)) {
        if (tramos.any((t) => t.$3.contains(i) && t.$3.any((j) => s[j] == v))) {
          continue;
        }
        s[i] = v;
        if (llenar(k + 1)) return true;
        s.remove(i);
      }
      return false;
    }

    llenar(0);
    return s;
  }

  int suma(Map<int, int> m, List<int> t) => t.fold(0, (a, i) => a + (m[i] ?? 0));

  void poner(int v) {
    final i = sel;
    if (i == null || fin) return;
    setState(() => valores[i] = v);
    final bien = tramos.every((t) =>
        t.$3.every((j) => (valores[j] ?? 0) > 0) &&
        t.$3.map((j) => valores[j]).toSet().length == t.$3.length &&
        suma(valores, t.$3) == suma(solucion, t.$3));
    if (bien) {
      fin = true;
      terminar(context, 'Kakuro', widget.nivel,
          detalle: 'Todas las sumas cuadran', onSiguiente: widget.siguiente);
    }
  }

  Widget casilla(int i) {
    if (blancas.contains(i)) {
      final v = valores[i] ?? 0;
      return _celda(v == 0 ? '' : '$v',
          ancho: 48,
          fondo: sel == i ? _marca : _papel,
          tocar: () => setState(() => sel = i));
    }
    // Abajo\derecha, como en un kakuro impreso.
    String clave(bool h) => tramos
        .where((t) => t.$1 == i && t.$2 == h)
        .map((t) => '${suma(solucion, t.$3)}')
        .join();
    final abajo = clave(false), derecha = clave(true);
    return _celda(
        '${abajo.isEmpty ? '' : '↓$abajo '}${derecha.isEmpty ? '' : '→$derecha'}',
        ancho: 48, fondo: const Color(0xFF45413C), color: Colors.white, letra: 11);
  }

  @override
  Widget build(BuildContext context) => _tablero('Kakuro', widget.nivel, [
        for (var f = 0; f < ancho; f++)
          [for (var c = 0; c < ancho; c++) casilla(f * ancho + c)]
      ], [
        for (var v = 1; v <= 9; v++) Boton('$v', () => poner(v), compacto: true),
        Boton('Borrar', () => poner(0), compacto: true),
      ]);
}

class Crucigrama extends StatefulWidget {
  const Crucigrama(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<Crucigrama> createState() => _CrucigramaE();
}

class _CrucigramaE extends State<Crucigrama> {
  late final azar = Random(widget.nivel * 53);
  late final tope = min(5 + widget.nivel ~/ 2, 12);
  late final meta = List.generate(4, (_) => azar.nextInt(tope) + 1);
  // Operaciones de: fila 1, fila 2, columna 1, columna 2.
  late final ops =
      List.generate(4, (_) => ['+', '−', '×'][azar.nextInt(widget.nivel < 5 ? 2 : 3)]);
  static const lineas = [(0, 1), (2, 3), (0, 2), (1, 3)];
  late final valores = [widget.nivel <= 8 ? meta[0] : 0, 0, 0, 0];
  int sel = 1;
  bool fin = false;

  int operar(List<int> t, int k) {
    final a = t[lineas[k].$1], b = t[lineas[k].$2];
    return ops[k] == '+' ? a + b : (ops[k] == '−' ? a - b : a * b);
  }

  void poner(int v) {
    if (fin) return;
    setState(() => valores[sel] = v);
    if (!valores.contains(0) &&
        List.generate(4, (k) => k)
            .every((k) => operar(valores, k) == operar(meta, k))) {
      fin = true;
      terminar(context, 'Crucigramas matemáticos', widget.nivel,
          detalle: 'Las cuatro operaciones cuadran',
          onSiguiente: widget.siguiente);
    }
  }

  Widget hueco(int i) => _celda(valores[i] == 0 ? '' : '${valores[i]}',
      fondo: sel == i ? _marca : _papel,
      tocar: () {
        if (i != 0 || widget.nivel > 8) setState(() => sel = i);
      });
  Widget signo(String t) =>
      _celda(t, fondo: Colors.transparent, color: Colors.white);
  Widget total(int k) =>
      _celda('${operar(meta, k)}', fondo: const Color(0xFFBFD8B0));

  @override
  Widget build(BuildContext context) =>
      _tablero('Crucigramas matemáticos', widget.nivel, [
        [hueco(0), signo(ops[0]), hueco(1), signo('='), total(0)],
        [signo(ops[2]), signo(''), signo(ops[3]), signo(''), signo('')],
        [hueco(2), signo(ops[1]), hueco(3), signo('='), total(1)],
        [signo('='), signo(''), signo('='), signo(''), signo('')],
        [total(2), signo(''), total(3), signo(''), signo('')],
      ], [
        for (var v = 1; v <= tope; v++)
          Boton('$v', () => poner(v), compacto: true),
      ]);
}
