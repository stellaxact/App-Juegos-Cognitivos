import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    // La ayuda se abre sola la primera vez: aquí se marca como ya vista.
    SharedPreferences.setMockInitialValues(
        {'ayuda_Ajedrez': true, 'ayuda_Sudoku': true});
    await progreso.cargar();
  });

  testWidgets('el catálogo abre Ajedrez contra bot y responde a e2-e4',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: App()));
    expect(find.text('Númina'), findsOneWidget);
    expect(find.textContaining('Entrena tu mente'), findsOneWidget);

    await tester.tap(find.byTooltip('Juegos'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Ajedrez'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajedrez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jugar con bots'));
    await tester.pumpAndSettle();
    expect(find.text('Mate en 1'), findsOneWidget);
    await tester.tap(find.text('Mate en 1'));
    await tester.pumpAndSettle();
    expect(find.text('Resolución de mate'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
  });

  testWidgets('el catálogo abre Sudoku contra bot',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: App()));
    expect(find.text('Númina'), findsOneWidget);
    expect(find.textContaining('Entrena tu mente'), findsOneWidget);

    await tester.tap(find.byTooltip('Juegos'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sudoku'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sudoku'));
    await tester.pumpAndSettle();
    expect(find.text('Nivel 1'), findsOneWidget);
    await tester.tap(find.text('Nivel 1'));
    await tester.pumpAndSettle();
    expect(find.text('Resolver'), findsOneWidget);
    await tester.tap(find.text('Resolver'));
    await tester.pumpAndSettle();
    expect(find.text('¡Bien hecho!'), findsOneWidget);
  });

  testWidgets('los retos de ajedrez permiten resolver el mate de la tontería',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: App()));
    await tester.tap(find.byTooltip('Retos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajedrez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mate de la tontería'));
    await tester.pumpAndSettle();
    expect(find.text('Resolución de mate'), findsOneWidget);
  });
}
