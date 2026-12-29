import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/retos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'compras': ['desbloqueo_aleatorio'],
      for (final j in juegosConRetos) 'ayuda_$j': true,
    });
    await progreso.cargar();
  });

  testWidgets('el centro de retos filtra por juego y ofrece modo aleatorio',
      (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.byTooltip('Retos'));
    await tester.pumpAndSettle();

    expect(find.text('Centro de retos'), findsOneWidget);
    expect(find.text('Todos los retos (${todosLosRetos.length})'), findsOneWidget);
    expect(find.text('Aleatorio'), findsOneWidget);

    final chipEcuacion = find.widgetWithText(ChoiceChip, 'Ecuación');
    for (var i = 0; i < 12 && chipEcuacion.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(-250, 0));
      await tester.pumpAndSettle();
    }
    expect(chipEcuacion, findsOneWidget);
    await tester.tap(chipEcuacion);
    await tester.pumpAndSettle();
    expect(find.text('Retos de Ecuación (6)'), findsOneWidget);
    expect(find.text('Tres sumandos'), findsOneWidget);
    expect(find.text('Mate de la tontería'), findsNothing);

    final chipAleatorio = find.widgetWithText(ChoiceChip, 'Aleatorio');
    await tester.tap(chipAleatorio);
    await tester.pumpAndSettle();
    expect(find.text('Reto sorpresa'), findsOneWidget);
    expect(find.text('¡Jugar reto aleatorio gratis!'), findsOneWidget);

    await tester.tap(find.text('¡Jugar reto aleatorio gratis!'));
    await tester.pumpAndSettle();
    expect(find.text('Reto sorpresa'), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });
}
