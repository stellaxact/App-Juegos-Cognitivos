import 'dart:math';

import 'package:app_juego_cognitivo/src/anuncios.dart';
import 'package:app_juego_cognitivo/src/juegos/acertijos.dart';
import 'package:app_juego_cognitivo/src/juegos/ajedrez.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle_motor.dart';
import 'package:app_juego_cognitivo/src/juegos/sudoku_motor.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/retos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder casilla(String nombre) => find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == nombre);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(
        {'ayuda_Ajedrez': true, 'ayuda_Ecuación': true});
    await progreso.cargar();
    progreso.retoPendiente = null;
  });

  group('retos', () {
    test('los identificadores no se repiten', () {
      expect(todosLosRetos.map((r) => r.id).toSet().length, todosLosRetos.length);
    });

    test('los retos con límite de movimientos se pueden superar', () {
      for (final r in todosLosRetos.where((r) => r.juego == '2048')) {
        // Cada jugada añade 2,2 puntos de media: la suma acota la ficha.
        final suma = (r.datos['limite']! as int) * 2.2;
        expect(suma, greaterThan((r.datos['meta']! as int) * 1.2),
            reason: r.id);
      }
      for (final r in todosLosRetos.where((r) => r.juego == 'Torres de Hanoi')) {
        expect(r.datos['limite'], (1 << (r.datos['discos']! as int)) - 1,
            reason: r.id);
      }
    });

    test('el sorteo respeta los bloqueos y no repite el anterior', () {
      final ajedrez = todosLosRetos.first;
      for (var i = 0; i < 200; i++) {
        final r = retoAleatorio(
            excluir: ajedrez, disponible: Progreso.juegosBase.contains);
        expect(Progreso.juegosBase, contains(r.juego));
        expect(r.id, isNot(ajedrez.id));
      }
    });
  });

  test('los acertijos de dos cifras tienen dos cifras en todos los niveles', () {
    final azar = Random(1);
    for (var i = 0; i < 500; i++) {
      final a = generarAcertijo(10, 1 + i % 20, azar);
      expect(a.respuesta, inInclusiveRange(10, 99));
    }
  });

  test('los 60 Sudokus tienen solución única', () {
    for (final d in Dificultad.values) {
      for (var n = 1; n <= Progreso.maxNivel; n++) {
        final s = Sudoku.nivel(d, n);
        expect(Sudoku.contarSoluciones([...s.inicial]), 1,
            reason: '${d.name} $n');
      }
    }
  });

  group('progreso', () {
    test('un reto abandonado no se cobra ganando en otro juego', () async {
      progreso.retoPendiente = 'Kakuro-3';
      await progreso.completar('Ajedrez', 1);
      expect(progreso.retoCompletado('Kakuro-3'), isFalse);
      expect(progreso.nivel('Ajedrez'), 2);

      progreso.retoPendiente = 'Kakuro-3';
      await progreso.completar('Kakuro', 3);
      expect(progreso.retoCompletado('Kakuro-3'), isTrue);
    });

    test('repetir un nivel ya superado no muestra ni da premio', () async {
      await progreso.completar('Ajedrez', 1);
      final (xp, monedas) = (progreso.xp, progreso.monedas);
      await progreso.completar('Ajedrez', 1);
      expect((progreso.ultimaXp, progreso.ultimasMonedas), (0, 0));
      expect((progreso.xp, progreso.monedas), (xp, monedas));
    });

    test('dos compras simultáneas solo cobran una vez', () async {
      await progreso.ganarMonedas(50);
      final r = await Future.wait([
        progreso.desbloquearJuego('2048'),
        progreso.desbloquearJuego('2048'),
      ]);
      expect(r.where((ok) => ok).length, 1);
      expect(progreso.monedas, 30);
    });
  });

  testWidgets('el anuncio solo paga si se ve entero', (tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
      contexto = c;
      return const SizedBox();
    })));
    final cerrado = verAnuncioRecompensado(contexto);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Anuncio completado'), findsNothing);
    await tester.tap(find.text('Cerrar sin premio'));
    await tester.pumpAndSettle();
    expect(await cerrado, isFalse);
    expect(progreso.monedas, 0);

    final visto = verAnuncioRecompensado(contexto);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anuncio completado'));
    await tester.pumpAndSettle();
    expect(await visto, isTrue);
    expect(progreso.monedas, Progreso.adPremio);
  });

  testWidgets('dar jaque al bot no termina la partida', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AjedrezPantalla(1)));
    await tester.pumpAndSettle();
    final estado = tester.state(find.byType(AjedrezPantalla)) as dynamic;
    estado.e = EstadoAjedrez.desdeFen('4k3/8/8/8/8/8/8/R3K3 w - - 0 1');
    await tester.tap(casilla('a1'));
    await tester.pumpAndSettle();
    await tester.tap(casilla('a8'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    // El bot ha respondido al jaque y vuelve a tocar al jugador.
    expect((estado.e as EstadoAjedrez).blancas, isTrue);
    expect(find.text('Tu turno'), findsOneWidget);
  });

  testWidgets('tras perder en Ecuación no se repite la ecuación revelada',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NerdlePantalla(nivel: 1)));
    final estado = tester.state<NerdleEstado>(find.byType(NerdlePantalla));
    final secreto = estado.secreto;
    final otra = ecuacionesFaciles.firstWhere((e) => e != secreto);
    for (var i = 0; i < intentosPorNivel(1); i++) {
      otra.split('').forEach(estado.poner);
      estado.enviar();
    }
    await tester.pumpAndSettle();
    expect(find.text('La ecuación era $secreto'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(estado.intentos, isEmpty);
    expect(estado.secreto, isNot(secreto));
  });
}
