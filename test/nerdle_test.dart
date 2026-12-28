import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle_motor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await progreso.cargar();
  });

  test('nerdle: evalúa con precedencia y rechaza expresiones inválidas', () {
    expect(evaluarExpresion('9+7+6'), 22);
    expect(evaluarExpresion('12-3*2'), 6);
    expect(evaluarExpresion('48/6+13'), 21);
    expect(evaluarExpresion('(3+4)'), isNull);
    expect(evaluarExpresion('5/2'), isNull);
    expect(evaluarExpresion('8/0'), isNull);
    expect(evaluarExpresion('01+2'), isNull);
    expect(evaluarExpresion('1++2'), isNull);
    expect(evaluarExpresion('1+'), isNull);
  });

  test('nerdle: todas las ecuaciones del banco y de los retos son válidas', () {
    final todas = [
      ...ecuacionesFaciles,
      ...ecuacionesMedias,
      ...ecuacionesDificiles,
      for (final r in retosEcuacion) r.ecuacion,
    ];
    for (final e in todas) {
      expect(e.length, 8, reason: e);
      expect(ecuacionValida(e), isTrue, reason: e);
    }
    expect(ecuacionValida('1+2+3=4'), isFalse);
    expect(ecuacionValida('9+7+6=22!'), isFalse);
  });

  test('nerdle: valoración respeta posiciones y repeticiones', () {
    expect(valorarIntento('9+7+6=22', '9+7+6=22'),
        List.filled(8, ValorLetra.exacto));
    final v = valorarIntento('9+7+6=22', '9+6+7=22');
    expect(v[0], ValorLetra.exacto);
    expect(v[2], ValorLetra.presente);
    expect(v[4], ValorLetra.presente);
    expect(valorarIntento('aaaa1111', 'aabb1122')[2], ValorLetra.ausente);
  });

  test('nerdle: genera ecuaciones válidas y ajusta intentos por nivel', () {
    for (var n = 1; n <= 20; n++) {
      final e = ecuacionDelNivel(n);
      expect(ecuacionValida(e), isTrue, reason: 'nivel $n');
      if (n <= 3) {
        expect(e.contains('*'), isFalse);
        expect(e.contains('/'), isFalse);
      }
    }
    expect(intentosPorNivel(1), 6);
    expect(intentosPorNivel(9), 5);
    expect(intentosPorNivel(20), 4);
    expect(pistaDisponible('9+7+6=22', ['9+7+6=22']), isNull);
    expect(pistaDisponible('9+7+6=22', [])?.caracter, '=');
  });

  testWidgets('nerdle: resuelve un reto escribiendo la ecuación exacta',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: NerdlePantalla(
        nivel: 1,
        reto: retosEcuacion.first,
        retoId: 'ecuacion-suma-tres',
      ),
    ));
    expect(find.text('Reto: Tres sumandos'), findsOneWidget);

    final estado = tester.state<NerdleEstado>(find.byType(NerdlePantalla));
    for (final c in '9+7+6=22'.split('')) {
      estado.poner(c);
    }
    await tester.pump();
    estado.enviar();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('¡Reto superado!'), findsOneWidget);
    await tester.pump();
    expect(progreso.retoCompletado('ecuacion-suma-tres'), isTrue);
  });

  testWidgets('nerdle: rechaza ecuaciones mal formadas y avisa',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NerdlePantalla(nivel: 1)));
    final estado = tester.state<NerdleEstado>(find.byType(NerdlePantalla));
    for (final c in '1+2+3=45'.split('')) {
      estado.poner(c);
    }
    await tester.pump();
    estado.enviar();
    await tester.pump();
    expect(find.textContaining('Ecuación no válida'), findsOneWidget);
  });
}
