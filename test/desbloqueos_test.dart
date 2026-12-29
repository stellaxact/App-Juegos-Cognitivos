import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/juegos/hanoi.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/tienda.dart';
import 'package:app_juego_cognitivo/src/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'ayuda_Ajedrez': true,
      'ayuda_Ecuación': true,
      'ayuda_Torres de Hanoi': true,
    });
    await progreso.cargar();
  });

  test('solo Ajedrez, Sudoku y Torres de Hanoi vienen desbloqueados', () {
    for (final j in Progreso.juegosBase) {
      expect(progreso.juegoDesbloqueado(j), isTrue, reason: j);
      expect(progreso.precioJuego(j), 0, reason: j);
    }
    expect(progreso.bloqueadosDe(Progreso.preciosDesbloqueo.keys).length, 11);
    expect(progreso.aleatorioDesbloqueado, isFalse);
    expect(progreso.onlineDesbloqueado, isFalse);
  });

  test('los juegos se desbloquean con monedas o con anuncio, sin cobrar dos veces',
      () async {
    expect(await progreso.desbloquearJuego('Ecuación'), isFalse);
    await progreso.ganarMonedas(30, 'Prueba');
    final antes = progreso.monedas;
    expect(await progreso.desbloquearJuego('Ecuación'), isTrue);
    expect(progreso.juegoDesbloqueado('Ecuación'), isTrue);
    expect(progreso.monedas, antes - Progreso.preciosDesbloqueo['Ecuación']!);
    expect(await progreso.desbloquearJuego('Ecuación'), isFalse);

    await progreso.desbloquearJuegoPorAnuncio('2048');
    expect(progreso.juegoDesbloqueado('2048'), isTrue);
    expect(progreso.monedas, antes - Progreso.preciosDesbloqueo['Ecuación']!);
  });

  test('el aleatorio solo se abre con anuncio y el 1 vs 1 solo con monedas',
      () async {
    await progreso.desbloquearAleatorioPorAnuncio();
    expect(progreso.aleatorioDesbloqueado, isTrue);
    expect(progreso.onlineDesbloqueado, isFalse);

    await progreso.ganarMonedas(30, 'Prueba');
    final antes = progreso.monedas;
    expect(await progreso.desbloquearOnline(), isTrue);
    expect(progreso.onlineDesbloqueado, isTrue);
    expect(progreso.monedas, antes - Progreso.precioDesbloqueoOnline);
  });

  testWidgets('la tienda muestra más artículos, anuncio grande y posiciones',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: Tienda()));
    await tester.pumpAndSettle();

    expect(find.text('Tienda y comunidad'), findsOneWidget);
    expect(find.text('Gana monedas viendo anuncios'), findsOneWidget);
    expect(find.textContaining('Ver anuncio'), findsWidgets);
    for (final titulo in [
      'Desbloquea más juegos',
      'Avatares',
      'Tablero global',
      'Tablero de Ajedrez',
      'Tablero de Sudoku',
      'Marcos de perfil',
      'Tabla de posiciones',
    ]) {
      for (var i = 0; i < 40 && find.text(titulo).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -600));
        await tester.pumpAndSettle();
      }
      expect(find.text(titulo), findsOneWidget, reason: titulo);
    }
    expect(avatares.length, greaterThanOrEqualTo(10));
    expect(tableros.length, greaterThanOrEqualTo(8));
    expect(marcos.length, greaterThanOrEqualTo(5));
  });

  testWidgets('pulsar un juego bloqueado ofrece anuncio o monedas',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    await tester.tap(find.byTooltip('Juegos'));
    await tester.pumpAndSettle();

    final tarjeta = find.widgetWithText(TarjetaJuego, 'Ecuación');
    await tester.ensureVisible(tarjeta);
    await tester.pumpAndSettle();
    await tester.tap(tarjeta);
    await tester.pumpAndSettle();

    expect(find.text('Desbloquear Ecuación'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '🪙 20'), findsOneWidget);

    await tester.tap(find.text('Ver anuncio'));
    await tester.pumpAndSettle();
    expect(find.text('Anuncio completado'), findsOneWidget);
    await tester.tap(find.text('Anuncio completado'));
    await tester.pumpAndSettle();
    expect(progreso.juegoDesbloqueado('Ecuación'), isTrue);
    expect(progreso.monedas, 0); // desbloquea, no paga además

    await tester.tap(tarjeta);
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('Torres de Hanoi con 9 discos es colorida y no desborda',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
        home: Marco(
            titulo: 'Torres de Hanoi · Nivel 7',
            child: Hanoi(7))));
    await tester.pumpAndSettle();
    expect(find.textContaining('torre derecha'), findsOneWidget);
    expect(find.text('¡Empieza aquí!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
