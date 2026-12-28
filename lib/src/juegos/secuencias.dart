import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme.dart';
import '../widgets.dart';
import '../efectos.dart';

class Secuencias extends StatefulWidget {
  const Secuencias(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<Secuencias> createState() => _Estado();
}

class _Estado extends State<Secuencias> {
  final azar = Random();
  int hechas = 0, errores = 0;
  String tipo = '', respuesta = '';
  List<String> terminos = [], opciones = [];

  @override
  void initState() {
    super.initState();
    nueva();
  }

  void nueva() {
    final n = widget.nivel;
    final a = azar.nextInt(5) + 1, d = azar.nextInt(3 + n ~/ 3) + 2;
    final disponibles = n >= 12
        ? 6
        : n >= 9
            ? 5
            : n >= 7
                ? 4
                : n >= 5
                    ? 3
                    : n >= 3
                        ? 2
                        : 1;
    final t = azar.nextInt(disponibles);
    if (t == 5) {
      final series = {
        'Σ 1/n': 'Diverge',
        'Σ 1/n²': 'Converge',
        'Σ (1/$d)ⁿ': 'Converge',
        'Σ ${d}ⁿ': 'Diverge',
        'Σ (−1)ⁿ/n': 'Converge',
        'Σ n/(n+$a)': 'Diverge',
        'Σ 1/(n(n+1))': 'Converge',
        'Σ 1/√n': 'Diverge',
      };
      final s = series.entries.elementAt(azar.nextInt(series.length));
      tipo = '¿Converge o diverge?';
      terminos = [s.key];
      respuesta = s.value;
      opciones = ['Converge', 'Diverge'];
      return;
    }
    String valor(int i) => switch (t) {
          0 => '${a + d * i}',
          1 => '${a * pow(d.clamp(2, 4), i)}',
          2 => '${i.isEven ? a + i ~/ 2 * d : 40 - i ~/ 2 * a}',
          3 => '${a + i}/${d + 2 * i}',
          _ => '1/${(a + i) * (a + i + 1)}',
        };
    tipo = const [
      'Aritmética',
      'Geométrica',
      'Alternante',
      'Fracciones',
      'Telescópica'
    ][t];
    terminos = [for (var i = 0; i < 5; i++) valor(i), '?'];
    respuesta = valor(5);
    opciones = {respuesta, valor(6), valor(7), valor(4)}.toList()..shuffle(azar);
  }

  void responder(String r) {
    if (hechas >= 5) return;
    setState(() {
      if (r != respuesta) errores++;
      hechas++;
      if (hechas < 5) nueva();
    });
    if (hechas == 5) {
      terminar(context, 'Secuencias y patrones', widget.nivel,
          gano: errores <= 1,
          detalle: 'Aciertos: ${5 - errores} de 5',
          onSiguiente: widget.siguiente);
    }
  }

  Widget casilla(String x) => Container(
        constraints: const BoxConstraints(minWidth: 62),
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: x == '?' ? TemaApp.oro : const Color(0xFFF1ECE0),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), offset: Offset(0, 4))
          ],
        ),
        child: Center(
          widthFactor: 1,
          child: Text(x,
              style: const TextStyle(
                  color: Color(0xFF26231F),
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        BarraNivel('Secuencias y patrones', widget.nivel, color: TemaApp.violeta),
        const SizedBox(height: 16),
        Text('Ronda ${min(hechas + 1, 5)} de 5  ·  Errores: $errores'),
        const SizedBox(height: 8),
        Text(tipo, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        entrada(
            clave: ValueKey(hechas),
            Wrap(
                spacing: 10,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [for (final x in terminos) casilla(x)])),
        const SizedBox(height: 28),
        Wrap(alignment: WrapAlignment.center, children: [
          for (final o in opciones) Boton(o, () => responder(o)),
        ]),
      ]);
}
