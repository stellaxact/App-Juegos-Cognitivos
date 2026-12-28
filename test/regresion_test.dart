import 'dart:math';

import 'package:app_juego_cognitivo/src/juegos/acertijos.dart';
import 'package:app_juego_cognitivo/src/juegos/ajedrez_motor.dart';
import 'package:app_juego_cognitivo/src/juegos/calculo.dart';
import 'package:app_juego_cognitivo/src/juegos/nerdle_motor.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/tienda.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dama-esquina admite varios mates y las pistas no se fijan a una sola',
      () {
    final reto = retosAjedrez.firstWhere((r) => r.id == 'dama-esquina');
    final e = EstadoAjedrez.desdeFen(reto.fen);
    final mates = matesEnUna(e);
    expect(mates.length, greaterThan(1));
    for (final m in mates) {
      final copia = e.copia();
      copia.aplicar(m.desde, m.hasta, promo: m.promo);
      expect(copia.estado(), 'jaque mate');
    }
    expect(mates, contains(reto.solucion));
  });

  test('generarAcertijo produce 12 tipos válidos y respuestas enteras', () {
    final reto = Random(7);
    final vistos = <int>{};
    for (var tipo = 0; tipo < 12; tipo++) {
      for (var nivel = 1; nivel <= 20; nivel += 4) {
        final a = generarAcertijo(tipo, nivel, reto);
        vistos.add(tipo);
        expect(a.pregunta.trim(), isNotEmpty);
        expect(a.respuesta, greaterThanOrEqualTo(0));
        expect(a.pista.trim(), isNotEmpty);
        expect(a.porque.trim(), isNotEmpty);
      }
    }
    expect(vistos.length, 12);
  });

  test('cálculo mental amplía su repertorio con la dificultad', () {
    final faciles = {
      for (var i = 0; i < 60; i++) generarOperacion(1).texto,
    };
    final dificiles = {
      for (var i = 0; i < 120; i++) generarOperacion(20).texto,
    };
    expect(dificiles.length, greaterThan(faciles.length));
    expect(dificiles.any((t) => t.contains('²') || t.contains('%')), isTrue);
    for (var i = 0; i < 100; i++) {
      expect(generarOperacion(20).resultado, greaterThanOrEqualTo(0));
    }
  });

  test('las pistas de Ecuación no se repiten y priorizan el signo =', () {
    const secreto = '9+7+6=22';
    final p1 = pistaDisponible(secreto, const []);
    expect(p1!.caracter, '=');
    expect(p1.indice, secreto.indexOf('='));
    final p2 = pistaDisponible(secreto, const [], excluir: {p1.indice});
    expect(p2!.indice, isNot(p1.indice));
    expect(p2.caracter, secreto[p2.indice]);
  });

  test('economía local: una moneda, tope diario, anuncios y saldo no negativo',
      () async {
    SharedPreferences.setMockInitialValues({});
    await progreso.cargar();
    progreso.retoPendiente = null;
    expect(progreso.monedas, 0);
    expect(await progreso.gastarMonedas(5, 'Prueba'), isFalse);

    expect(await progreso.ganarMonedas(40), 40);
    expect(await progreso.ganarMonedas(30), Progreso.topeDiario - 40);
    expect(progreso.monedas, Progreso.topeDiario);
    // Los anuncios no tienen límite ni dependen del tope de las partidas.
    expect(await progreso.reclamarAnuncio(), Progreso.adPremio);

    SharedPreferences.setMockInitialValues({'monedas': 8});
    await progreso.cargar();
    expect(await progreso.gastarMonedas(3, 'Azar'), isTrue);
    expect(progreso.monedas, 5);
    await progreso.fijarMonedasSinAsiento(2);
    expect(progreso.monedas, 2);
  });

  test('personalización por juego con herencia del tablero global', () async {
    SharedPreferences.setMockInitialValues({});
    await progreso.cargar();
    expect(tableroEquipado('Ajedrez'), tableros.first.id);
    final madera = tableros.firstWhere((t) => t.id == 'madera').colores;
    final oceano = tableros.firstWhere((t) => t.id == 'oceano').colores;
    await progreso.equipar('tablero_Ajedrez', 'madera');
    expect(tableroEquipado('Ajedrez'), 'madera');
    expect(tableroEquipado('Sudoku'), tableros.first.id);
    expect(coloresTableroPara('Ajedrez'), madera);
    await progreso.equipar('tablero', 'oceano');
    expect(tableroEquipado('Sudoku'), 'oceano');
    expect(coloresTableroPara('Sudoku'), oceano);
    expect(tableroEquipado('Ajedrez'), 'madera');
  });
}
