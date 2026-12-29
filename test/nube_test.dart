import 'dart:async';
import 'dart:io';
import 'package:app_juego_cognitivo/src/avatar.dart';
import 'package:app_juego_cognitivo/src/cuenta.dart';
import 'package:app_juego_cognitivo/src/cuenta_firebase.dart';
import 'package:app_juego_cognitivo/src/fusion.dart';
import 'package:app_juego_cognitivo/src/nube.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlmacenFalso implements AlmacenNube {
  final docs = <String, Datos>{};
  int escrituras = 0;
  bool sinRed = false;

  /// Guarda, pero la respuesta se pierde por el camino.
  bool pierdeRespuesta = false;
  Future<void> Function()? durante;

  @override
  Future<void> actualizar(
      String uid, Datos? Function(Datos? actual) cambio) async {
    if (sinRed) throw StateError('sin red');
    final nuevo = cambio(docs[uid]);
    await durante?.call();
    if (nuevo != null) {
      docs[uid] = nuevo;
      escrituras++;
    }
    if (pierdeRespuesta) throw TimeoutException('respuesta perdida');
  }

  @override
  Future<void> borrar(String uid) async {
    if (sinRed) throw StateError('sin red');
    docs.remove(uid);
  }
}

class _Fallo implements Exception {}

class ProveedorFalso implements ProveedorCuenta {
  final c = StreamController<Usuario?>.broadcast(sync: true);
  @override
  bool get admiteGoogle => true;
  @override
  Stream<Usuario?> get cambios => c.stream;
  @override
  Future<void> salir() async => c.add(null);
  @override
  Future<void> entrarConGoogle() async {}
  @override
  Future<void> entrarConCorreo(String correo, String clave) async {}
  @override
  Future<void> crearConCorreo(String correo, String clave) async {}
  @override
  Future<void> recuperarClave(String correo) async {}
  @override
  Future<void> confirmar(String? clave) async {}
  bool fallaEliminar = false;
  int eliminadas = 0;
  @override
  Future<void> eliminar() async {
    if (fallaEliminar) throw _Fallo();
    eliminadas++;
    c.add(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('fusión', () {
    test('suma lo ganado y gastado en cada equipo desde la última vez', () {
      final r = fusionar(
        base: {'monedas': 25, 'xp': 100},
        local: {'monedas': 5, 'xp': 150}, // gastó 20
        nube: {'monedas': 35, 'xp': 120}, // otro equipo ganó 10
      );
      expect(r['monedas'], 15);
      expect(r['xp'], 170);
    });

    test('sin base no suma dos veces: se queda con el mayor', () {
      final r = fusionar(local: {'monedas': 30}, nube: {'monedas': 40});
      expect(r['monedas'], 40);
    });

    test('nunca deja monedas negativas', () {
      final r = fusionar(
          base: {'monedas': 20}, local: {'monedas': 0}, nube: {'monedas': 5});
      expect(r['monedas'], 0);
    });

    test('conserva todos los retos y compras y el nivel más alto', () {
      final r = fusionar(base: const {}, local: {
        'retos': ['a'],
        'compras': ['x'],
        'niveles': {'2048': 5, 'KenKen': 2},
      }, nube: {
        'retos': ['b'],
        'compras': ['x', 'y'],
        'niveles': {'2048': 3, 'Kakuro': 7},
      });
      expect(r['retos'], ['a', 'b']);
      expect(r['compras'], ['x', 'y']);
      expect(r['niveles'], {'2048': 5, 'Kakuro': 7, 'KenKen': 2});
    });

    test('el tope diario de otro día no se arrastra', () {
      final r = fusionar(
          base: const {},
          local: {'diaGanado': 10, 'ganadoHoy': 4},
          nube: {'diaGanado': 9, 'ganadoHoy': 50});
      expect(r['ganadoHoy'], 4);
    });

    test('ignora datos de la nube con tipos o valores absurdos', () {
      final r = normalizar({
        'monedas': -5,
        'xp': 'mucho',
        'niveles': {'2048': 999, 'x': 'y'},
        'retos': [1, 'a'],
        'clave rara': true,
      });
      expect(r['monedas'], 0);
      expect(r['xp'], 0);
      expect((r['niveles']! as Map)['2048'], 20);
      expect(r['retos'], ['a']);
      expect(r.containsKey('clave rara'), isFalse);
    });
  });

  test('las reglas de Firestore admiten todo lo que se guarda', () {
    final reglas = File('firestore.rules').readAsStringSync();
    for (final campo in [...normalizar(const {}).keys, 'envios', 'actualizado']) {
      expect(reglas, contains("'$campo'"), reason: 'falta $campo');
    }
  });

  group('sincronización', () {
    late AlmacenFalso almacen;
    late ProveedorFalso proveedor;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progreso.cargar();
      proveedor = ProveedorFalso();
      almacen = AlmacenFalso();
      cuenta.usar(proveedor);
      nube.usar(almacen);
    });
    tearDown(() {
      nube.usar(null);
      cuenta.usar(null);
    });

    Future<void> entrar(String id) async {
      proveedor.c.add(Usuario(id: id));
      await nube.sincronizar();
    }

    test('lo jugado sin cuenta se sube al entrar por primera vez', () async {
      await progreso.completar('2048', 1);
      final saldo = progreso.monedas;
      expect(saldo, greaterThan(0));
      await entrar('ana');
      expect(almacen.docs['ana']!['monedas'], saldo);
      expect(progreso.monedas, saldo);
      expect(nube.estado, EstadoNube.guardada);
    });

    test('un equipo nuevo recupera todo el progreso', () async {
      almacen.docs['ana'] = {
        'monedas': 77,
        'xp': 500,
        'niveles': {'2048': 9},
        'retos': ['r1'],
        'nombre': 'Ana',
      };
      await entrar('ana');
      expect(progreso.monedas, 77);
      expect(progreso.nivel('2048'), 9);
      expect(progreso.retoCompletado('r1'), isTrue);
      expect(progreso.nombreJugador, 'Ana');
    });

    test('exportar e importar no pierden nada', () async {
      await progreso.completar('Cálculo mental', 1);
      await progreso.reclamarAnuncio();
      await progreso.ponerNombre('Ana');
      await progreso.equipar('tablero_Ajedrez', 'madera');
      final copia = progreso.exportar();
      await progreso.importar(const {});
      expect(progreso.monedas, 0);
      expect(progreso.nivel('Cálculo mental'), 1);
      await progreso.importar(copia);
      expect(progreso.exportar(), copia);
    });

    test('dos cuentas en el mismo equipo no mezclan su progreso', () async {
      await progreso.completar('2048', 1);
      final deAna = progreso.monedas;
      await entrar('ana');
      await entrar('beto');
      expect(progreso.monedas, 0);
      expect(progreso.nivel('2048'), 1);
      expect(almacen.docs['beto']!['monedas'], 0);
      await entrar('ana');
      expect(progreso.monedas, deAna);
      expect(progreso.nivel('2048'), 2);
    });

    test('sin conexión guarda al recuperarla, también tras cambiar de cuenta',
        () async {
      await entrar('ana');
      almacen.sinRed = true;
      await progreso.reclamarAnuncio();
      await nube.sincronizar();
      expect(nube.estado, EstadoNube.pendiente);
      expect(progreso.monedas, 2);
      almacen.sinRed = false;
      await entrar('beto');
      expect(progreso.monedas, 0);
      await entrar('ana');
      expect(almacen.docs['ana']!['monedas'], 2);
    });

    test('si se pierde la respuesta, las monedas no se duplican', () async {
      await entrar('ana');
      await progreso.reclamarAnuncio();
      almacen.pierdeRespuesta = true;
      await nube.sincronizar();
      expect(almacen.docs['ana']!['monedas'], 2);
      almacen.pierdeRespuesta = false;
      await progreso.reclamarAnuncio();
      await nube.sincronizar();
      expect(progreso.monedas, 4);
      expect(almacen.docs['ana']!['monedas'], 4);
    });

    test('lo ganado mientras se guarda no se pierde', () async {
      await entrar('ana');
      await progreso.reclamarAnuncio();
      almacen.durante = () async {
        almacen.durante = null;
        await progreso.reclamarAnuncio();
      };
      await nube.sincronizar();
      expect(progreso.monedas, 4);
      expect(almacen.docs['ana']!['monedas'], 4);
    });

    test('sin cambios no escribe', () async {
      await entrar('ana');
      final antes = almacen.escrituras;
      await nube.sincronizar();
      expect(almacen.escrituras, antes);
    });

    test('guarda lo pendiente antes de cerrar la sesión', () async {
      await entrar('ana');
      await progreso.reclamarAnuncio();
      await cuenta.salir();
      expect(almacen.docs['ana']!['monedas'], 2);
      expect(nube.estado, EstadoNube.inactiva);
    });
  });

  group('eliminar la cuenta', () {
    late AlmacenFalso almacen;
    late ProveedorFalso proveedor;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progreso.cargar();
      proveedor = ProveedorFalso();
      almacen = AlmacenFalso();
      cuenta.usar(proveedor);
      nube.usar(almacen);
      await progreso.reclamarAnuncio();
      proveedor.c.add(const Usuario(id: 'ana'));
      await nube.sincronizar();
      expect(almacen.docs, contains('ana'));
    });
    tearDown(() {
      nube.usar(null);
      cuenta.usar(null);
    });

    test('borra la nube y la cuenta, y deja lo del dispositivo', () async {
      await cuenta.eliminar();
      await nube.sincronizar();
      expect(almacen.docs, isEmpty);
      expect(proveedor.eliminadas, 1);
      expect(cuenta.usuario, isNull);
      expect(nube.estado, EstadoNube.inactiva);
      expect(progreso.monedas, 2);
      final p = await SharedPreferences.getInstance();
      expect(p.getKeys().where((k) => k.startsWith('nube_')), isEmpty);
    });

    test('si no se puede borrar la nube, la cuenta sigue', () async {
      almacen.sinRed = true;
      await expectLater(cuenta.eliminar(), throwsA(isA<ErrorCuenta>()));
      expect(proveedor.eliminadas, 0);
      expect(cuenta.usuario, isNotNull);
      expect(almacen.docs, contains('ana'));
    });

    test('si falla la cuenta, su progreso vuelve a la nube', () async {
      proveedor.fallaEliminar = true;
      await expectLater(cuenta.eliminar(), throwsA(isA<ErrorCuenta>()));
      await nube.sincronizar();
      expect(almacen.docs['ana']!['monedas'], 2);
    });

    test('lo pendiente de otra cuenta del equipo no se pierde', () async {
      proveedor.c.add(const Usuario(id: 'beto'));
      await nube.sincronizar();
      almacen.sinRed = true;
      for (var i = 0; i < 3; i++) {
        await progreso.reclamarAnuncio();
      }
      await nube.sincronizar();
      almacen.sinRed = false;
      proveedor.c.add(const Usuario(id: 'ana'));
      await nube.sincronizar();
      await cuenta.eliminar();
      proveedor.c.add(const Usuario(id: 'beto'));
      await nube.sincronizar();
      expect(almacen.docs['beto']!['monedas'], 6);
      expect(progreso.monedas, 6);
    });
  });

  group('foto', () {
    test('solo acepta direcciones https', () {
      expect(fotoSegura('https://ejemplo.com/a.png'), isNotNull);
      expect(fotoSegura('http://ejemplo.com/a.png'), isNull);
      expect(fotoSegura(null), isNull);
    });

    testWidgets('usa la foto de Google salvo con un avatar de la tienda',
        (t) async {
      SharedPreferences.setMockInitialValues({});
      await progreso.cargar();
      final proveedor = ProveedorFalso();
      cuenta.usar(proveedor);
      addTearDown(() => cuenta.usar(null));
      await t.pumpWidget(const MaterialApp(home: AvatarJugador()));
      expect(find.byType(Image), findsNothing);

      proveedor.c.add(const Usuario(id: 'a', foto: 'https://ejemplo.com/a.png'));
      await t.pump();
      expect(find.byType(Image), findsOneWidget);
      // En las pruebas la red falla: debe quedar el icono, no un hueco.
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);

      await progreso.equipar('avatar', 'cohete');
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);
    });
  });
}
