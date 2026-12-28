import 'package:app_juego_cognitivo/src/juegos/ajedrez.dart';
import 'package:flutter_test/flutter_test.dart';

/// Índice de una casilla: file (a=0..h=7), rank (1..8).
int casilla(int file, int rank) => (8 - rank) * 8 + file;

void main() {
  test('ajedrez: al inicio hay 20 jugadas legales para las blancas', () {
    final e = EstadoAjedrez.inicial();
    expect(e.movimientosLegales().length, 20);
  });

  test('ajedrez: el mate de la tontería se detecta', () {
    final e = EstadoAjedrez.inicial();
    // 1. f3 e5 2. g4 Qh4#
    expect(e.hacer(casilla(5, 2), casilla(5, 3)), isTrue); // f2-f3
    expect(e.hacer(casilla(4, 7), casilla(4, 5)), isTrue); // e7-e5
    expect(e.hacer(casilla(6, 2), casilla(6, 4)), isTrue); // g2-g4
    expect(e.hacer(casilla(3, 8), casilla(7, 4)), isTrue); // d8-h4
    expect(e.enReyCapturada('w'), isTrue);
    expect(e.estado(), 'jaque mate');
  });

  test('ajedrez: un movimiento ilegal no se aplica', () {
    final e = EstadoAjedrez.inicial();
    // La dama no puede saltar de d1 a h5.
    expect(e.hacer(casilla(3, 1), casilla(7, 5)), isFalse);
    expect(e.t[casilla(3, 1)]!.startsWith('w'), isTrue);
  });
}
