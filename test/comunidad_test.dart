import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'ayuda_Ajedrez': true});
    await progreso.cargar();
  });

  testWidgets('Comunidad muestra Top mundial y abre el 1 vs 1 sin servidor',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const App());
    await tester.tap(find.byTooltip('Comunidad'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Desbloquear 1 vs 1'), findsOneWidget);
    await tester.tap(find.text('Desbloquear 1 vs 1 · 🪙 20'));
    await tester.pumpAndSettle();
    expect(find.text('Ajedrez 1 vs 1'), findsOneWidget);
    expect(find.textContaining('Conectar con el servidor'), findsOneWidget);
  });
}
