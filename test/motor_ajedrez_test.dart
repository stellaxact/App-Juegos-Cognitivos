import 'dart:math';

import 'package:app_juego_cognitivo/src/juegos/ajedrez_motor.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cuenta posiciones a una profundidad: detecta cualquier error de reglas.
int perft(EstadoAjedrez e, int prof) {
  if (prof == 0) return 1;
  var total = 0;
  for (final j in e.jugadasLegales()) {
    total += perft(e.copia()..hacer(j.desde, j.hasta, promo: j.promo), prof - 1);
  }
  return total;
}

void main() {
  test('perft coincide con los valores conocidos', () {
    expect(perft(EstadoAjedrez.inicial(), 3), 8902);
    // Kiwipete: enroques, clavadas, capturas al paso y promociones.
    final kiwipete = EstadoAjedrez.desdeFen(
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
    expect(perft(kiwipete, 2), 2039);
    // Posición 3: capturas al paso que destapan jaques.
    final finales =
        EstadoAjedrez.desdeFen('8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1');
    expect(perft(finales, 3), 2812);
    // Posición 5: promociones con captura.
    final promociones = EstadoAjedrez.desdeFen(
        'rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8');
    expect(perft(promociones, 2), 1486);
  });

  test('los contadores del FEN avanzan como manda el estándar', () {
    final e = EstadoAjedrez.inicial();
    e.hacer(62, 45); // Cf3
    expect(e.aFen(), endsWith(' b KQkq - 1 1'));
    e.hacer(1, 18); // Cc6
    expect(e.aFen(), endsWith(' w KQkq - 2 2'));
    e.hacer(52, 36); // e4
    expect(e.medioTurno, 0);
  });

  test('tablas por material insuficiente y por 50 jugadas', () {
    String estado(String fen) => EstadoAjedrez.desdeFen(fen).estado();
    expect(estado('k7/8/8/8/8/8/8/K7 w - - 0 1'), 'tablas');
    expect(estado('k7/8/8/8/8/8/8/KN6 w - - 0 1'), 'tablas');
    expect(estado('k7/8/8/8/8/8/P7/K7 w - - 0 1'), 'blancas');
    expect(estado('k7/8/8/8/8/8/8/KNN5 w - - 0 1'), 'blancas');
    expect(estado('k7/8/8/8/8/8/8/K6R w - - 100 80'), 'tablas');
    // El mate tiene prioridad sobre las 50 jugadas.
    expect(estado('R5k1/5ppp/8/8/8/8/8/6K1 b - - 100 80'), 'jaque mate');
  });

  test('la promoción acepta la pieza con o sin color', () {
    for (final promo in ['N', 'wN']) {
      final e = EstadoAjedrez.desdeFen('8/P6k/8/8/8/8/8/K7 w - - 0 1');
      expect(e.hacer(8, 0, promo: promo), isTrue);
      expect(e.t[0], 'wN');
    }
  });

  test('Maestro y Gran Maestro no regalan la dama; el Intermedio sí', () {
    final e = EstadoAjedrez.desdeFen('k7/8/8/3p4/4p3/8/8/K2Q4 w - - 0 1');
    const cebo = Jugada(59, 27); // Dxd5: gratis en `e`, defendido por e6 abajo
    final defendido =
        EstadoAjedrez.desdeFen('k7/8/4p3/3p4/8/8/8/K2Q4 w - - 0 1');
    for (final n in [NivelBot.maestro, NivelBot.granMaestro]) {
      expect(mejorJugada(defendido, n, azar: Random(1)), isNot(cebo));
    }
    expect(mejorJugada(defendido, NivelBot.intermedio, azar: Random(1)), cebo);
    expect(mejorJugada(e, NivelBot.granMaestro, azar: Random(1)), cebo);
  });

  test('Gran Maestro encuentra un mate en dos', () {
    // Escalera: 1.Ta7 (o Tb7) y mate en la octava fila.
    final e = EstadoAjedrez.desdeFen('7k/8/8/8/8/8/R7/1R4K1 w - - 0 1');
    final j = mejorJugada(e, NivelBot.granMaestro, azar: Random(1))!;
    e.hacer(j.desde, j.hasta);
    for (final r in e.jugadasLegales()) {
      final c = e.copia()..hacer(r.desde, r.hasta, promo: r.promo);
      expect(matesEnUna(c), isNotEmpty, reason: 'tras $j $r');
    }
  });

  test('el bot respeta el límite de tiempo y no altera la posición', () {
    final e = EstadoAjedrez.desdeFen(
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
    final fen = e.aFen();
    final crono = Stopwatch()..start();
    final j = mejorJugada(e, NivelBot.granMaestro, limiteMs: 200);
    expect(crono.elapsedMilliseconds, lessThan(1500));
    expect(e.jugadasLegales(), contains(j));
    expect(e.aFen(), fen);
  });
}
