import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets.dart';

class KenKen extends StatefulWidget {
  const KenKen(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<KenKen> createState() => _Estado();
}

class _Estado extends State<KenKen> {
  late final n = widget.nivel <= 6 ? 4 : (widget.nivel <= 13 ? 5 : 6);
  late final List<int> jaula = List.filled(n * n, -1);
  late final List<int> valores = List.filled(n * n, 0);
  final pistas = <int, (String, int)>{};
  int sel = 0;
  bool fin = false;

  @override
  void initState() {
    super.initState();
    final azar = Random(widget.nivel);
    List<int> orden() => List.generate(n, (i) => i)..shuffle(azar);
    final f = orden(), c = orden(), v = orden();
    final solucion = [
      for (var i = 0; i < n * n; i++) v[(f[i ~/ n] + c[i % n]) % n] + 1
    ];
    var id = 0;
    for (var i = 0; i < n * n; i++) {
      if (jaula[i] >= 0) continue;
      final celdas = [i];
      jaula[i] = id;
      final tope = 2 + azar.nextInt(2);
      while (celdas.length < tope) {
        final libres = [
          for (final x in celdas)
            for (final y in [if (x % n < n - 1) x + 1, if (x + n < n * n) x + n])
              if (jaula[y] < 0) y
        ];
        if (libres.isEmpty) break;
        final y = libres[azar.nextInt(libres.length)];
        jaula[y] = id;
        celdas.add(y);
      }
      final nums = [for (final x in celdas) solucion[x]]..sort();
      final ops = [
        if (nums.length == 1) '',
        if (nums.length > 1) ...['+', '×'],
        if (nums.length == 2) '−',
        if (nums.length == 2 && nums[1] % nums[0] == 0) '÷',
      ];
      final op = ops[azar.nextInt(ops.length)];
      pistas[id] = (op, calcular(op, nums));
      id++;
    }
  }

  /// [nums] llega ordenado de menor a mayor.
  int calcular(String op, List<int> nums) => switch (op) {
        '+' => nums.reduce((a, b) => a + b),
        '×' => nums.reduce((a, b) => a * b),
        '−' => nums.last - nums.first,
        '÷' => nums.last ~/ nums.first,
        _ => nums.first,
      };

  bool get resuelto {
    if (valores.contains(0)) return false;
    for (var k = 0; k < n; k++) {
      if ({for (var j = 0; j < n; j++) valores[k * n + j]}.length != n) return false;
      if ({for (var j = 0; j < n; j++) valores[j * n + k]}.length != n) return false;
    }
    return pistas.entries.every((p) {
      final nums = [
        for (var i = 0; i < n * n; i++)
          if (jaula[i] == p.key) valores[i]
      ]..sort();
      final (op, meta) = p.value;
      if (op == '÷' && nums.last % nums.first != 0) return false;
      return calcular(op, nums) == meta;
    });
  }

  void poner(int v) {
    if (fin) return;
    setState(() => valores[sel] = v);
    if (resuelto) {
      fin = true;
      terminar(context, 'KenKen', widget.nivel,
          detalle: 'Rejilla de $n×$n completada', onSiguiente: widget.siguiente);
    }
  }

  BorderSide lado(int i, int? vecino) => vecino != null && jaula[vecino] == jaula[i]
      ? const BorderSide(color: Colors.black12)
      : const BorderSide(color: Color(0xFF26231F), width: 2.5);

  Widget casilla(int i) {
    final primera = jaula.indexOf(jaula[i]) == i;
    final (op, meta) = pistas[jaula[i]]!;
    return GestureDetector(
      onTap: () => setState(() => sel = i),
      child: Container(
        decoration: BoxDecoration(
          color: sel == i ? const Color(0xFFF7C948) : const Color(0xFFF6F1E4),
          border: Border(
            top: lado(i, i >= n ? i - n : null),
            bottom: lado(i, i + n < n * n ? i + n : null),
            left: lado(i, i % n > 0 ? i - 1 : null),
            right: lado(i, i % n < n - 1 ? i + 1 : null),
          ),
        ),
        child: Stack(children: [
          if (primera)
            Positioned(
                left: 3,
                top: 1,
                child: Text('$meta$op',
                    style: const TextStyle(
                        color: Color(0xFF26231F),
                        fontSize: 12,
                        fontWeight: FontWeight.w800))),
          Center(
              child: Text(valores[i] == 0 ? '' : '${valores[i]}',
                  style: const TextStyle(
                      color: Color(0xFF1B4F9C),
                      fontSize: 26,
                      fontWeight: FontWeight.w700))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        BarraNivel('KenKen', widget.nivel),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: n,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(n * n, casilla),
        ),
        const SizedBox(height: 12),
        if (!valores.contains(0) && !fin)
          const Text('Algo no cuadra: revisa filas, columnas y operaciones.'),
        Wrap(alignment: WrapAlignment.center, children: [
          for (var v = 1; v <= n; v++) Boton('$v', () => poner(v)),
          Boton('Borrar', () => poner(0)),
        ]),
      ]);
}
