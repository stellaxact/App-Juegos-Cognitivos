import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/juegos/sudoku_motor.dart';
import 'package:app_juego_cognitivo/src/juegos/sudoku_pantalla.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder casilla(String nombre) => find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == nombre);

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
    expect(find.text('Ajedrez contra bot'), findsOneWidget);
    await tester.tap(casilla('e2'));
    await tester.pumpAndSettle();
    await tester.tap(casilla('e4'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    // Dos espacios separan la jugada blanca de la respuesta del bot.
    expect(find.textContaining('1. e2-e4  '), findsOneWidget);
    expect(find.text('Tu turno'), findsOneWidget);
  });

  testWidgets('el catálogo abre Sudoku y al resolverlo sube de nivel',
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
    await tester.tap(find.text('Fácil, nivel 1'));
    await tester.pumpAndSettle();
    expect(find.text('Sudoku Fácil, nivel 1'), findsOneWidget);

    final juego = Sudoku.nivel(Dificultad.facil, 1);
    final estado = tester.state(find.byType(SudokuPantalla)) as dynamic;
    for (var i = 0; i < 81; i++) {
      if (juego.inicial[i] != 0) continue;
      estado.sel = i;
      estado.poner(juego.solucion[i]);
    }
    await tester.pumpAndSettle();
    expect(find.text('¡Tablero resuelto!'), findsOneWidget);
    expect(find.text('+50 XP'), findsOneWidget);
    expect(progreso.nivel('Sudoku-facil'), 2);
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
    expect(find.text('Reto: Mate de la tontería'), findsOneWidget);
    await tester.tap(casilla('d8'));
    await tester.pumpAndSettle();
    await tester.tap(casilla('h4'));
    await tester.pumpAndSettle();
    expect(find.text('¡Reto superado!'), findsOneWidget);
    expect(progreso.retoCompletado('ajedrez-tonteria'), isTrue);
  });
}
