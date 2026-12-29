import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/servicio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'apoyo/canal_falso.dart';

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
    // Sin saldo el botón de compra está desactivado.
    final comprar = find.widgetWithText(FilledButton, 'Desbloquear (20 🪙)');
    expect(tester.widget<FilledButton>(comprar).onPressed, isNull);

    await progreso.ganarMonedas(30, 'Prueba');
    await tester.pumpAndSettle();
    await tester.tap(comprar);
    await tester.pumpAndSettle();
    expect(progreso.onlineDesbloqueado, isTrue);
    expect(progreso.monedas, 10);

    await tester.tap(find.text('Entrar al 1 vs 1'));
    await tester.pumpAndSettle();
    expect(find.text('Conectar con el servidor'), findsOneWidget);
    servicio.conector = (_) => CanalFalso(fallo: Exception('caído'));
    addTearDown(() => servicio.conector = WebSocketChannel.connect);
    await tester.tap(find.text('Conectar con el servidor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudo conectar'), findsOneWidget);
    expect(find.textContaining('Buscar rival'), findsNothing);
  });
}
