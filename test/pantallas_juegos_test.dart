import 'dart:math';

import 'package:app_juego_cognitivo/src/juegos/acertijos.dart';
import 'package:app_juego_cognitivo/src/juegos/ajedrez.dart';
import 'package:app_juego_cognitivo/src/juegos/calculo.dart';
import 'package:app_juego_cognitivo/src/juegos/hanoi.dart';
import 'package:app_juego_cognitivo/src/juegos/juego2048.dart';
import 'package:app_juego_cognitivo/src/juegos/kenken.dart';
import 'package:app_juego_cognitivo/src/juegos/mastermind.dart';
import 'package:app_juego_cognitivo/src/juegos/memoria.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle.dart';
import 'package:app_juego_cognitivo/src/juegos/rejillas.dart';
import 'package:app_juego_cognitivo/src/juegos/secuencias.dart';
import 'package:app_juego_cognitivo/src/juegos/sudoku_motor.dart';
import 'package:app_juego_cognitivo/src/juegos/sudoku_pantalla.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pantalla de cada juego tal y como la abre `main.dart`.
final juegos = <String, Widget Function(int nivel)>{
  'Ajedrez': (n) => AjedrezPantalla(n),
  'Ecuación': (n) => NerdlePantalla(nivel: n),
  'Sudoku': (n) =>
      SudokuPantalla(dificultad: Dificultad.facil, nivel: n),
  for (final MapEntry(:key, :value) in <String, Widget Function(int)>{
    '2048': (n) => Juego2048(n),
    'Torres de Hanoi': (n) => Hanoi(n),
    'Cálculo mental': (n) => Calculo(n),
    'Mastermind': (n) => Mastermind(n),
    'Memoria numérica': (n) => Memoria(n),
    'Secuencias y patrones': (n) => Secuencias(n),
    'Kakuro': (n) => Kakuro(n),
    'Nonogram': (n) => Nonogram(n),
    'KenKen': (n) => KenKen(n),
    'Crucigramas matemáticos': (n) => Crucigrama(n),
    'Acertijos matemáticos': (n) => Acertijos(n),
  }.entries)
    key: (n) => Marco(titulo: '$key · Nivel $n', child: value(n)),
};

Future<dynamic> abrir(WidgetTester tester, String juego, int nivel, Type tipo,
    {Size tamano = const Size(1200, 1800)}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
      MaterialApp(key: UniqueKey(), home: juegos[juego]!(nivel)));
  await tester.pump(const Duration(seconds: 1));
  return tester.state(find.byType(tipo));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(
        {for (final j in juegos.keys) 'ayuda_$j': true});
    await progreso.cargar();
    progreso.retoPendiente = null;
  });

  for (final MapEntry(key: juego, value: crear) in juegos.entries) {
    testWidgets('$juego se dibuja sin errores en móvil y escritorio',
        (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      for (final tamano in const [Size(375, 812), Size(1280, 900)]) {
        tester.view.physicalSize = tamano;
        for (final nivel in const [1, 10, 20]) {
          await tester.pumpWidget(
              MaterialApp(key: UniqueKey(), home: crear(nivel)));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull,
              reason: '$juego nivel $nivel en $tamano');
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  Future<void> esperarVictoria(WidgetTester tester, String juego) async {
    await tester.pumpAndSettle();
    expect(find.text('Nivel 1 superado'), findsOneWidget);
    expect(progreso.nivel(juego), 2);
  }

  testWidgets('Hanoi se gana con la solución óptima', (tester) async {
    final e = await abrir(tester, 'Torres de Hanoi', 1, Hanoi);
    void mover(int n, int de, int a, int por) {
      if (n == 0) return;
      mover(n - 1, de, por, a);
      e.tocar(de);
      e.tocar(a);
      mover(n - 1, por, a, de);
    }

    mover(3, 0, 2, 1);
    expect(e.movimientos, 7);
    await esperarVictoria(tester, 'Torres de Hanoi');
  });

  testWidgets('2048 une fichas una sola vez y se gana al llegar a la meta',
      (tester) async {
    final e = await abrir(tester, '2048', 1, Juego2048);
    final t = e.t as List<int>;
    t.setAll(0, [2, 2, 2, 2, ...List.filled(12, 0)]);
    e.mover(0);
    expect(t.take(2), [4, 4]);
    t.setAll(0, [32, 32, ...List.filled(14, 0)]);
    e.mover(0);
    await esperarVictoria(tester, '2048');
  });

  testWidgets('Mastermind puntúa repeticiones y se gana con el código',
      (tester) async {
    final e = await abrir(tester, 'Mastermind', 1, Mastermind);
    e.secreto = [1, 1, 2, 3];
    for (final n in const [1, 2, 1, 1]) {
      e.poner(n);
    }
    await e.enviar();
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget); // 1 exacta, 2 desplazadas
    for (final n in const [1, 1, 2, 3]) {
      e.poner(n);
    }
    e.enviar();
    await esperarVictoria(tester, 'Mastermind');
  });

  testWidgets('Memoria oculta el número y valida la respuesta', (tester) async {
    final e = await abrir(tester, 'Memoria numérica', 1, Memoria);
    final numero = e.numero as String;
    expect(find.text(numero), findsOneWidget);
    // El temporizador usa el reloj real: se espera a que termine.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 3100)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(numero), findsNothing);
    await tester.enterText(find.byType(TextField), numero);
    await tester.tap(find.text('Comprobar'));
    await esperarVictoria(tester, 'Memoria numérica');
  });

  testWidgets('Kakuro se gana con una solución válida', (tester) async {
    final e = await abrir(tester, 'Kakuro', 1, Kakuro);
    for (final MapEntry(:key, :value)
        in (e.solucion as Map<int, int>).entries) {
      e.sel = key;
      e.poner(value);
    }
    await esperarVictoria(tester, 'Kakuro');
  });

  testWidgets('Nonogram se gana pintando el dibujo', (tester) async {
    final e = await abrir(tester, 'Nonogram', 1, Nonogram);
    final meta = e.meta as List<bool>;
    for (var i = 0; i < meta.length; i++) {
      if (meta[i]) e.tocar(i);
    }
    await esperarVictoria(tester, 'Nonogram');
  });

  testWidgets('Crucigrama se gana con los valores correctos', (tester) async {
    final e = await abrir(tester, 'Crucigramas matemáticos', 1, Crucigrama);
    for (var i = 1; i < 4; i++) {
      e.sel = i;
      e.poner((e.meta as List<int>)[i]);
    }
    await esperarVictoria(tester, 'Crucigramas matemáticos');
  });

  testWidgets('KenKen tiene solución y se gana al completarla',
      (tester) async {
    final e = await abrir(tester, 'KenKen', 1, KenKen);
    // Fuerza bruta: todas las rejillas latinas de 4×4 (576).
    final n = e.n as int;
    final valores = e.valores as List<int>;
    bool llenar(int i) {
      if (i == n * n) return e.resuelto as bool;
      for (var v = 1; v <= n; v++) {
        var cabe = true;
        for (var k = 0; k < i; k++) {
          if (valores[k] == v && (k ~/ n == i ~/ n || k % n == i % n)) {
            cabe = false;
          }
        }
        if (!cabe) continue;
        valores[i] = v;
        if (llenar(i + 1)) return true;
        valores[i] = 0;
      }
      return false;
    }

    expect(llenar(0), isTrue);
    e.sel = 0;
    e.poner(valores[0]);
    await esperarVictoria(tester, 'KenKen');
  });

  testWidgets('Secuencias ofrece siempre la respuesta y se gana acertando',
      (tester) async {
    final e = await abrir(tester, 'Secuencias y patrones', 1, Secuencias);
    for (var i = 0; i < 5; i++) {
      expect(e.opciones, contains(e.respuesta));
      e.responder(e.respuesta);
    }
    await esperarVictoria(tester, 'Secuencias y patrones');
  });

  testWidgets('Cálculo ofrece siempre la respuesta y se gana acertando',
      (tester) async {
    final e = await abrir(tester, 'Cálculo mental', 1, Calculo);
    final total = e.total as int;
    for (var i = 0; i < total; i++) {
      expect(e.opciones, contains(e.resultado));
      e.responder(e.resultado);
      await tester.pump(const Duration(milliseconds: 450));
    }
    await esperarVictoria(tester, 'Cálculo mental');
  });

  testWidgets('perder no sube de nivel ni da premio', (tester) async {
    final e = await abrir(tester, 'Secuencias y patrones', 1, Secuencias);
    for (var i = 0; i < 5; i++) {
      e.responder('mal');
    }
    await tester.pumpAndSettle();
    expect(find.text('Inténtalo de nuevo'), findsOneWidget);
    expect((progreso.nivel('Secuencias y patrones'), progreso.monedas), (1, 0));
  });

  test('evaluación de respuestas de cálculo coherente', () {
    // La respuesta nunca es negativa: el teclado de opciones no lo admite.
    for (var i = 0; i < 2000; i++) {
      expect(generarOperacion(1 + Random(i).nextInt(20)).resultado,
          greaterThanOrEqualTo(0));
    }
  });
}
