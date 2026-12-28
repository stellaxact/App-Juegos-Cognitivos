import 'package:flutter/material.dart';

/// Piezas dibujadas: blancas claras con borde oscuro, negras al revés.
class Pieza extends StatelessWidget {
  const Pieza(this.tipo, this.blanca, {super.key});
  final String tipo;
  final bool blanca;
  @override
  Widget build(BuildContext context) => AspectRatio(
      aspectRatio: 1, child: CustomPaint(painter: _Pintor(tipo, blanca)));
}

class _Pintor extends CustomPainter {
  _Pintor(this.tipo, this.blanca);
  final String tipo;
  final bool blanca;

  Path _poligono(List<double> p) => Path()
    ..addPolygon(
        [for (var i = 0; i < p.length; i += 2) Offset(p[i], p[i + 1])], true);
  Path _circulo(double x, double y, double r) =>
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final partes = <Path>[
      _poligono([24, 80, 76, 80, 80, 92, 20, 92]),
      ...switch (tipo) {
        'P' => [_poligono([36, 80, 44, 48, 56, 48, 64, 80]), _circulo(50, 36, 15)],
        'R' => [
            _poligono([32, 80, 35, 40, 65, 40, 68, 80]),
            _poligono([27, 40, 27, 18, 38, 18, 38, 27, 45, 27, 45, 18, 55, 18,
              55, 27, 62, 27, 62, 18, 73, 18, 73, 40]),
          ],
        'N' => [
            _poligono([33, 80, 46, 52, 20, 58, 17, 45, 40, 22, 43, 8, 53, 19,
              70, 28, 76, 52, 70, 80]),
          ],
        'B' => [
            _poligono([36, 80, 44, 62, 56, 62, 64, 80]),
            Path()..addOval(const Rect.fromLTRB(33, 19, 67, 66)),
            _circulo(50, 14, 7),
          ],
        'Q' => [
            _poligono([30, 80, 17, 28, 36, 52, 50, 18, 64, 52, 83, 28, 70, 80]),
            _circulo(17, 25, 7),
            _circulo(50, 14, 7),
            _circulo(83, 25, 7),
          ],
        _ => [
            _poligono([31, 80, 22, 45, 40, 35, 60, 35, 78, 45, 69, 80]),
            _poligono([45, 36, 45, 24, 34, 24, 34, 15, 45, 15, 45, 4, 55, 4,
              55, 15, 66, 15, 66, 24, 55, 24, 55, 36]),
          ],
      },
    ];
    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.round
      ..color = blanca ? const Color(0xFF26231F) : const Color(0xFFE9E4D8);
    final relleno = Paint()
      ..color = blanca ? const Color(0xFFFFFDF6) : const Color(0xFF2E2A27);
    // Primero todos los bordes y luego los rellenos: queda una sola silueta.
    for (final p in partes) {
      canvas.drawPath(p, borde);
    }
    for (final p in partes) {
      canvas.drawPath(p, relleno);
    }
  }

  @override
  bool shouldRepaint(_Pintor o) => o.tipo != tipo || o.blanca != blanca;
}
