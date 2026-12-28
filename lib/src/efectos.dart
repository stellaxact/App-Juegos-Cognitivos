import 'dart:math';
import 'package:flutter/material.dart';

/// Animaciones cortas y finitas (no bloquean pumpAndSettle en las pruebas).
Widget _animar(Key? clave, int ms, Widget child,
        Widget Function(double t, Widget hijo) pintar) =>
    TweenAnimationBuilder<double>(
      key: clave,
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: ms),
      child: child,
      builder: (_, t, hijo) => pintar(t, hijo!),
    );

/// Aparece subiendo y fundiendo.
Widget entrada(Widget child, {Key? clave}) => _animar(clave, 350, child, (t, h) {
      final c = Curves.easeOutCubic.transform(t);
      return Opacity(
          opacity: c,
          child: Transform.translate(offset: Offset(0, 18 * (1 - c)), child: h));
    });

/// Rebota cada vez que cambia [valor].
Widget rebote(Object valor, Widget child) => _animar(
    ValueKey(valor),
    220,
    child,
    (t, h) => Transform.scale(
        scale: .7 + .3 * Curves.easeOutBack.transform(t), child: h));

/// Sacude el contenido (para errores).
Widget sacudida(Widget child, {Key? clave}) => _animar(
    clave,
    350,
    child,
    (t, h) => Transform.translate(
        offset: Offset(sin(t * pi * 6) * 5 * (1 - t), 0), child: h));

/// Lluvia de confeti alrededor de [child].
Widget confeti(Widget child) => _animar(
    null, 1100, child, (t, h) => CustomPaint(foregroundPainter: _Confeti(t), child: h));

/// Motivo de tablero de ajedrez para fondos.
class Damero extends CustomPainter {
  const Damero(this.opacidad);
  final double opacidad;

  @override
  void paint(Canvas canvas, Size size) {
    const lado = 36.0;
    final pintura = Paint()..color = Colors.white.withValues(alpha: opacidad);
    for (var x = 0; x * lado < size.width; x++) {
      for (var y = 0; y * lado < size.height; y++) {
        if ((x + y).isEven) {
          canvas.drawRect(Rect.fromLTWH(x * lado, y * lado, lado, lado), pintura);
        }
      }
    }
  }

  @override
  bool shouldRepaint(Damero anterior) => anterior.opacidad != opacidad;
}

class _Confeti extends CustomPainter {
  _Confeti(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final azar = Random(7);
    final centro = size.center(Offset.zero);
    for (var i = 0; i < 40; i++) {
      final a = azar.nextDouble() * 2 * pi, d = 40 + azar.nextDouble() * 90;
      final p = centro + Offset(cos(a) * d * t, sin(a) * d * t + 70 * t * t);
      canvas.drawCircle(p, 2 + azar.nextDouble() * 3,
          Paint()..color = Colors.primaries[i % 18].withValues(alpha: 1 - t));
    }
  }

  @override
  bool shouldRepaint(_Confeti anterior) => anterior.t != t;
}
