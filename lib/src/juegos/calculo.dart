import 'dart:math';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import '../widgets.dart';
import '../efectos.dart';

final _azar = Random();

class OperacionCalculo {
  const OperacionCalculo(this.texto, this.resultado);
  final String texto;
  final int resultado;
}

/// Genera operaciones de dificultad creciente sin repetir siempre el mismo
/// patrón: cada nivel amplía el abanico de estructuras disponibles.
OperacionCalculo generarOperacion(int nivel) {
  final a = _azar.nextInt(6 + nivel) + 3;
  final b = _azar.nextInt(5 + nivel) + 3;
  final c = _azar.nextInt(4 + nivel) + 2;
  final ops = <OperacionCalculo>[
    OperacionCalculo('$a + $b + $c', a + b + c),
    OperacionCalculo('${a + b + c} − $b − $c', a),
  ];
  if (nivel >= 2) {
    final m = _azar.nextInt(min(nivel + 2, 12)) + 2;
    ops.add(OperacionCalculo('$a × $m', a * m));
  }
  if (nivel >= 3) {
    final divisor = _azar.nextInt(9) + 2;
    final cociente = _azar.nextInt(nivel + 4) + 3;
    ops.add(OperacionCalculo('${divisor * cociente} ÷ $divisor', cociente));
  }
  if (nivel >= 5) {
    ops.add(OperacionCalculo('$a × $b + $c', a * b + c));
    ops.add(OperacionCalculo('$a × $b − $c', a * b - c));
  }
  if (nivel >= 7) {
    final p = _azar.nextInt(7) + 2;
    final q = _azar.nextInt(7) + 2;
    final r = _azar.nextInt(6 + nivel ~/ 2) + 2;
    ops.add(OperacionCalculo('($p + $q) × $r', (p + q) * r));
    final (mayor, menor) = p >= q ? (p, q) : (q, p);
    ops.add(OperacionCalculo('($mayor − $menor) × $r', (mayor - menor) * r));
  }
  if (nivel >= 9) {
    final x = _azar.nextInt(10 + nivel) + 4;
    ops.add(OperacionCalculo('$x²', x * x));
    ops.add(OperacionCalculo('$x² − $c²', x * x - c * c));
  }
  if (nivel >= 11) {
    final d = _azar.nextInt(8 + nivel ~/ 2) + 3;
    final e = _azar.nextInt(6 + nivel ~/ 3) + 2;
    final f = _azar.nextInt(9) + 2;
    ops.add(OperacionCalculo('$d × $e − $f', d * e - f));
    ops.add(OperacionCalculo('$d × $e + $f × $c', d * e + f * c));
  }
  if (nivel >= 15) {
    final base = _azar.nextInt(8) + 2;
    final porcentaje = [10, 20, 25, 50][_azar.nextInt(4)];
    ops.add(OperacionCalculo('$porcentaje % de ${base * 100}', base * porcentaje));
    final g = _azar.nextInt(9) + 3;
    final h = _azar.nextInt(7) + 3;
    final (mayor, menor) = a >= b ? (a, b) : (b, a);
    ops.add(OperacionCalculo('($g + $h) × ($mayor − $menor)',
        (g + h) * (mayor - menor)));
  }
  final validas = ops.where((o) => o.resultado >= 0).toList();
  return validas[_azar.nextInt(validas.length)];
}

class Calculo extends StatefulWidget {
  const Calculo(
    this.nivel, {
    super.key,
    this.siguiente,
    this.retoId,
  });
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;

  @override
  State<Calculo> createState() => _CalculoE();
}

class _CalculoE extends State<Calculo> {
  late final total =
      widget.retoId != null ? 12 : 10 + min((widget.nivel - 1) ~/ 5, 5);
  late final permitidos = widget.nivel >= 15 ? 1 : 2;
  int hechas = 0, errores = 0, resultado = 0;
  String pregunta = '';
  List<int> opciones = [];
  int? elegida;
  bool _esperando = false;

  @override
  void initState() {
    super.initState();
    nueva();
  }

  void nueva() {
    final op = generarOperacion(widget.nivel);
    pregunta = op.texto;
    resultado = op.resultado;
    final d = (resultado % 7) + 2;
    final e = (resultado % 5) + 3;
    final alternativas = <int>{
      resultado,
      resultado + 1,
      resultado - 1,
      resultado + 2,
      resultado - 2,
      resultado + 10,
      resultado - 10,
      resultado + d,
      resultado - e,
    }..removeWhere((x) => x < 0);
    final lista = alternativas.toList()..shuffle(_azar);
    opciones = lista.take(4).toList();
    if (!opciones.contains(resultado)) opciones[0] = resultado;
    opciones.shuffle(_azar);
    elegida = null;
  }

  Future<void> responder(int r) async {
    if (_esperando || hechas >= total) return;
    _esperando = true;
    final correcto = r == resultado;
    setState(() {
      elegida = r;
      if (!correcto) errores++;
      hechas++;
    });
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    _esperando = false;
    if (hechas >= total) {
      final gano = errores <= permitidos;
      if (widget.retoId != null) {
        if (gano) await progreso.completarReto(widget.retoId!);
        if (!mounted) return;
        _dialogoReto(gano);
      } else {
        await terminar(context, 'Cálculo mental', widget.nivel,
            gano: gano,
            detalle: 'Aciertos: ${total - errores} de $total '
                '(máx. $permitidos errores)',
            onSiguiente: widget.siguiente);
      }
    } else {
      setState(nueva);
    }
  }

  void _dialogoReto(bool gano) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
                size: 56, color: gano ? TemaApp.oro : TemaApp.rojo),
            const SizedBox(height: 12),
            Text(gano ? '¡Reto superado!' : 'Inténtalo de nuevo',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
            const SizedBox(height: 8),
            Text('Aciertos: ${total - errores} de $total',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(c);
                if (gano && widget.siguiente != null) {
                  widget.siguiente!();
                } else {
                  setState(() {
                    hechas = 0;
                    errores = 0;
                    nueva();
                  });
                }
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text(gano && widget.siguiente != null
                  ? 'Siguiente reto'
                  : 'Reintentar'),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: ChipDato(Icons.flag_rounded,
                        'Pregunta ${min(hechas + 1, total)} de $total',
                        TemaApp.acentoClaro),
                  ),
                  const SizedBox(width: 8),
                  ChipDato(Icons.error_outline_rounded,
                      '$errores/$permitidos errores', TemaApp.rojo),
                ]),
                if (widget.retoId == null) ...[
                  const SizedBox(height: 12),
                  BarraNivel('Cálculo mental', widget.nivel,
                      color: TemaApp.acentoClaro),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: hechas / total,
                      minHeight: 5,
                      backgroundColor: TemaApp.superficie3,
                      valueColor:
                          const AlwaysStoppedAnimation(TemaApp.acento),
                    ),
                  ),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 18),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
            decoration: BoxDecoration(
              gradient: TemaApp.degradadoVerde,
              borderRadius: BorderRadius.circular(20),
            ),
            child: entrada(clave: ValueKey(hechas), Text(pregunta,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                    letterSpacing: -1)),
          ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(builder: (_, c) {
            final cols = c.maxWidth >= 360 ? 2 : 1;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.6,
              children: [
                for (final o in opciones)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        backgroundColor: elegida == o
                            ? (o == resultado ? TemaApp.exacto : TemaApp.rojo)
                            : TemaApp.superficie2,
                        foregroundColor: elegida == o && o == resultado
                            ? Colors.black
                            : TemaApp.texto,
                        textStyle: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: TemaApp.borde)),
                      ),
                      onPressed: () => responder(o),
                      child: Text('$o'),
                    ),
                  ),
              ],
            );
          }),
        ],
      );
}
