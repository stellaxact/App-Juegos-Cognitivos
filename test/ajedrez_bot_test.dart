import 'dart:math';

import 'package:app_juego_cognitivo/src/juegos/ajedrez_motor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FEN inicial coincide con el tablero de salida', () {
    final e = EstadoAjedrez.inicial();
    expect(e.aFen(),
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
    expect(e.movimientosLegales().length, 20);
  });

  test('FEN personalizado conserva turno, enroques y casilla en passant', () {
    final e = EstadoAjedrez.desdeFen(
        'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq g3 0 2');
    expect(e.blancas, isFalse);
    expect(e.ep, 46); // g3
    expect(e.derechos, {'K', 'Q', 'k', 'q'});
    expect(e.aFen(),
        'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq g3 0 2');
  });

  test('los derechos de enroque se actualizan al mover una torre', () {
    final e = EstadoAjedrez.inicial();
    expect(e.hacer(55, 39), isTrue); // h2-h4
    expect(e.hacer(8, 24), isTrue); // a7-a5
    expect(e.hacer(63, 47), isTrue); // h1-h3
    expect(e.derechos.contains('K'), isFalse);
    expect(e.derechos.contains('Q'), isTrue);
  });

  test('todos los retos tácticos tienen una solución de jaque mate', () {
    for (final reto in retosAjedrez) {
      final e = EstadoAjedrez.desdeFen(reto.fen);
      final s = reto.solucion;
      expect(e.jugadasLegales().any((j) =>
          j.desde == s.desde && j.hasta == s.hasta),
          isTrue,
          reason: 'Solución ilegal en ${reto.id}');
      expect(e.hacer(s.desde, s.hasta, promo: s.promo), isTrue,
          reason: 'No se pudo aplicar la solución en ${reto.id}');
      expect(e.estado(), 'jaque mate',
          reason: 'La solución no da mate en ${reto.id}');
    }
  });

  test('el bot Maestro encuentra el mate de la tontería', () {
    final e = EstadoAjedrez.desdeFen(retosAjedrez
        .firstWhere((r) => r.id == 'tonteria')
        .fen);
    final j = mejorJugada(e, NivelBot.maestro, azar: Random(1));
    expect(j, isNotNull);
    final despues = EstadoAjedrez.desdeFen(e.aFen());
    expect(despues.hacer(j!.desde, j.hasta, promo: j.promo), isTrue);
    expect(despues.estado(), 'jaque mate');
  });

  test('los tres niveles devuelven jugadas legales desde la salida', () {
    for (final nivel in NivelBot.values) {
      final e = EstadoAjedrez.inicial();
      final j = mejorJugada(e, nivel, azar: Random(7));
      expect(j, isNotNull);
      expect(e.jugadasLegales().contains(j), isTrue);
    }
  });
}
