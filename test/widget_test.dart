import 'package:app_juego_cognitivo/src/juegos/sudoku_motor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cada dificultad genera un tablero con solución única', () {
    for (final d in Dificultad.values) {
      final s = Sudoku.nivel(d, 1);
      expect(Sudoku.contarSoluciones([...s.inicial]), 1);
    }
  });
}
