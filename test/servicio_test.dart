import 'package:app_juego_cognitivo/src/comunidad.dart';
import 'package:app_juego_cognitivo/src/piezas.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/servicio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'apoyo/canal_falso.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'compras': ['desbloqueo_1vs1'],
    });
    await progreso.cargar();
  });

  test('solo se envía la cuenta por canales cifrados o al propio equipo', () {
    expect(Servicio.uriSocket('http://localhost:8080'),
        Uri.parse('ws://localhost:8080/ws'));
    expect(Servicio.uriSocket('https://numina.example'),
        Uri.parse('wss://numina.example/ws'));
    expect(Servicio.uriSocket('http://numina.example'), isNull);
    expect(Servicio.uriSocket('ftp://localhost'), isNull);
    expect(Servicio.uriSocket('no es una url'), isNull);
  });

  test('sin servidor no se declara en línea y avisa', () async {
    final s = Servicio(conector: (_) => CanalFalso(fallo: Exception('caído')));
    final aviso = s.eventos.first;
    await s.conectar();
    expect(s.enLinea, isFalse);
    expect(s.conectando, isFalse);
    expect((await aviso)['tipo'], 'error');
  });

  test('un servidor que no da la bienvenida tampoco cuenta como conexión',
      () async {
    final s = Servicio(
        conector: (_) => CanalFalso(daBienvenida: false),
        espera: const Duration(milliseconds: 30));
    await s.conectar();
    expect(s.enLinea, isFalse);
  });

  test('conecta una sola vez, ignora basura y detecta la desconexión',
      () async {
    final canal = CanalFalso();
    var aperturas = 0;
    final s = Servicio(conector: (_) {
      aperturas++;
      return canal;
    });
    await s.iniciar();
    await Future.wait([s.conectar(), s.conectar()]);
    expect(s.enLinea, isTrue);
    expect(aperturas, 1);
    expect(canal.enviados.single['id'], s.idCuenta);

    for (final basura in ['{roto', '[1,2]', 42, '{"cuenta":7}']) {
      canal.entrada.add(basura);
    }
    await pumpEventQueue();
    expect(s.enLinea, isTrue);
    expect(s.cuenta?['elo'], 1200);

    await canal.entrada.close();
    await pumpEventQueue();
    expect(s.enLinea, isFalse);
  });

  testWidgets('1 vs 1: cada jugador ve sus piezas abajo y abandona una vez',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final canal = CanalFalso();
    servicio.conector = (_) => canal;
    addTearDown(() => servicio.conector = WebSocketChannel.connect);

    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (c) => TextButton(
                onPressed: () => Navigator.push(
                    c,
                    MaterialPageRoute<void>(
                        builder: (_) => const OnlineAjedrez())),
                child: const Text('abrir')))));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectar con el servidor'));
    await tester.pumpAndSettle();
    expect(servicio.enLinea, isTrue);
    await tester.tap(find.textContaining('Buscar rival'));
    await tester.pumpAndSettle();
    expect(canal.tipos, contains('emparejar'));

    double altura(bool blanca) => tester
        .getCenter(find.byWidgetPredicate(
            (w) => w is Pieza && w.tipo == 'K' && w.blanca == blanca))
        .dy;
    for (final color in ['blancas', 'negras']) {
      canal.responder({
        'tipo': 'partida',
        'partidaId': color,
        'color': color,
        'fen': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      });
      await tester.pumpAndSettle();
      final miaBlanca = color == 'blancas';
      expect(altura(miaBlanca), greaterThan(altura(!miaBlanca)), reason: color);
    }

    await tester.tap(find.byTooltip('Abandonar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await tester.pumpAndSettle();
    expect(canal.tipos.where((t) => t == 'abandonar').length, 1);

    // Cierra la conexión global para no afectar a otras pruebas.
    await tester.runAsync(canal.entrada.close);
    await tester.pumpAndSettle();
    expect(servicio.enLinea, isFalse);
  });
}
