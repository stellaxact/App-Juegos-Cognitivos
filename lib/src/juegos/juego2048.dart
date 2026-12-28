import 'dart:math';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import '../widgets.dart';
import '../efectos.dart';

final _azar = Random();

Color _colorFicha(int v) => switch (v) {
      2 => const Color(0xFFEEE4DA),
      4 => const Color(0xFFEDE0C8),
      8 => const Color(0xFFF2B179),
      16 => const Color(0xFFF59563),
      32 => const Color(0xFFF67C5F),
      64 => const Color(0xFFF65E3B),
      128 => const Color(0xFFEDCF72),
      256 => const Color(0xFFEDCC61),
      512 => const Color(0xFFEDC850),
      1024 => TemaApp.acento,
      _ => TemaApp.azul,
    };

class Juego2048 extends StatefulWidget {
  const Juego2048(
    this.nivel, {
    super.key,
    this.siguiente,
    this.retoId,
    this.metaFija,
    this.limiteMovimientos,
  });
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;
  final int? metaFija;
  final int? limiteMovimientos;

  @override
  State<Juego2048> createState() => _E2048();
}

class _E2048 extends State<Juego2048> {
  late final meta = widget.metaFija ?? (64 << min(widget.nivel - 1, 7));
  final t = List.filled(16, 0);
  bool fin = false;
  int movimientos = 0;

  @override
  void initState() {
    super.initState();
    reiniciar();
  }

  void reiniciar() {
    setState(() {
      t.fillRange(0, 16, 0);
      movimientos = 0;
      fin = false;
      aparecer();
      aparecer();
    });
  }

  void aparecer() {
    final libres = [for (var i = 0; i < 16; i++) if (t[i] == 0) i];
    if (libres.isNotEmpty) {
      t[libres[_azar.nextInt(libres.length)]] = _azar.nextInt(10) == 0 ? 4 : 2;
    }
  }

  int indice(int dir, int linea, int k) {
    final p = dir.isOdd ? 3 - k : k;
    return dir < 2 ? linea * 4 + p : p * 4 + linea;
  }

  void mover(int dir) {
    if (fin) return;
    var cambio = false;
    setState(() {
      for (var l = 0; l < 4; l++) {
        final v = [
          for (var k = 0; k < 4; k++)
            if (t[indice(dir, l, k)] != 0) t[indice(dir, l, k)]
        ];
        for (var k = 0; k + 1 < v.length; k++) {
          if (v[k] == v[k + 1]) {
            v[k] *= 2;
            v.removeAt(k + 1);
          }
        }
        for (var k = 0; k < 4; k++) {
          final i = indice(dir, l, k), n = k < v.length ? v[k] : 0;
          if (t[i] != n) cambio = true;
          t[i] = n;
        }
      }
      if (cambio) {
        movimientos++;
        aparecer();
      }
    });
    final gano = t.any((x) => x >= meta);
    final bloqueado = !t.contains(0) &&
        List.generate(16, (i) => i).every((i) =>
            (i % 4 == 3 || t[i] != t[i + 1]) &&
            (i > 11 || t[i] != t[i + 4]));
    final agotado = widget.limiteMovimientos != null &&
        movimientos >= widget.limiteMovimientos!;
    if (gano || bloqueado || agotado) {
      fin = true;
      _final(gano, 'Ficha máxima: ${t.reduce(max)} en $movimientos movimientos');
    }
  }

  Future<void> _final(bool gano, String detalle) async {
    if (widget.retoId != null) {
      if (gano) await progreso.completarReto(widget.retoId!);
    } else if (gano) {
      await terminar(context, '2048', widget.nivel,
          gano: true, detalle: detalle, onSiguiente: widget.siguiente);
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: gano
                  ? TemaApp.degradadoOro
                  : TemaApp.degradadoDe(TemaApp.rojo),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
                size: 36, color: Colors.black),
          ),
          const SizedBox(height: 16),
          Text(gano ? '¡Reto superado!' : 'Inténtalo de nuevo',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: TemaApp.texto)),
          const SizedBox(height: 8),
          Text(detalle, textAlign: TextAlign.center),
          if (gano) ...[
            const SizedBox(height: 14),
            const ChipDato(Icons.bolt_rounded, '+60 XP (1.ª vez)', TemaApp.oro),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(c);
              if (gano && widget.siguiente != null) {
                widget.siguiente!();
              } else {
                reiniciar();
              }
            },
            icon: const Icon(Icons.refresh_rounded),
            label: Text(gano && widget.siguiente != null
                ? 'Siguiente reto'
                : 'Reintentar'),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              Navigator.pop(context);
            },
            child: const Text('Volver'),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Row(children: [
                  const Icon(Icons.grid_3x3_rounded,
                      color: TemaApp.azul, size: 24),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Une fichas iguales',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  ChipDato(Icons.flag_rounded, 'Meta $meta', TemaApp.azul),
                ]),
                if (widget.retoId == null) ...[
                  const SizedBox(height: 12),
                  BarraNivel('2048', widget.nivel, color: TemaApp.azul),
                ] else if (widget.limiteMovimientos != null) ...[
                  const SizedBox(height: 10),
                  ChipDato(Icons.timer_rounded,
                      '${widget.limiteMovimientos! - movimientos} movimientos',
                      TemaApp.oro),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onHorizontalDragEnd: (d) {
              final x = d.primaryVelocity ?? 0;
              if (x.abs() > 40) mover(x > 0 ? 1 : 0);
            },
            onVerticalDragEnd: (d) {
              final y = d.primaryVelocity ?? 0;
              if (y.abs() > 40) mover(y > 0 ? 3 : 2);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: TemaApp.superficie2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: TemaApp.borde),
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.count(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final v in t)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color:
                              v == 0 ? TemaApp.superficie3 : _colorFicha(v),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: rebote(v, Text(
                          v == 0 ? '' : '$v',
                          style: TextStyle(
                            fontSize: v >= 1024 ? 24 : 32,
                            fontWeight: FontWeight.w800,
                            color: v == 0
                                ? TemaApp.texto
                                : (v < 128 ? Colors.black87 : Colors.white),
                          ),
                        )),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(children: [
              const Text('Desliza el tablero para mover las fichas'),
              Boton('Reiniciar', reiniciar, icono: Icons.refresh_rounded),
            ]),
          ),
        ],
      );
}
