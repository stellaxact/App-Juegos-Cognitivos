import 'dart:async';
import 'package:app_juego_cognitivo/main.dart';
import 'package:app_juego_cognitivo/src/cuenta.dart';
import 'package:app_juego_cognitivo/src/cuenta_firebase.dart';
import 'package:app_juego_cognitivo/src/firebase_config.dart';
import 'package:app_juego_cognitivo/src/pantalla_cuenta.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProveedorFalso implements ProveedorCuenta {
  ProveedorFalso({this.admiteGoogle = true});
  final _c = StreamController<Usuario?>.broadcast();
  final llamadas = <String>[];
  Object? fallo;
  Completer<void>? pausa;

  @override
  final bool admiteGoogle;
  @override
  Stream<Usuario?> get cambios => _c.stream;

  Future<void> _paso(String nombre, [Usuario? u, bool emite = true]) async {
    llamadas.add(nombre);
    await pausa?.future;
    if (fallo != null) throw fallo!;
    if (emite) _c.add(u);
  }

  @override
  Future<void> entrarConGoogle() => _paso(
      'google',
      const Usuario(
          id: 'g', nombre: 'Ana', correo: 'ana@ejemplo.com', correoVerificado: true));
  @override
  Future<void> entrarConCorreo(String correo, String clave) =>
      _paso('entrar $correo', Usuario(id: 'c', correo: correo));
  @override
  Future<void> crearConCorreo(String correo, String clave) =>
      _paso('crear $correo', Usuario(id: 'c', correo: correo));
  @override
  Future<void> recuperarClave(String correo) =>
      _paso('recuperar $correo', null, false);
  @override
  Future<void> salir() => _paso('salir');
  @override
  Future<void> confirmar(String? clave) =>
      _paso('confirmar $clave', null, false);
  @override
  Future<void> eliminar() => _paso('eliminar');
}

class _AuthFalso extends Fake implements FirebaseAuth {
  AuthCredential? recibida;
  @override
  Future<UserCredential> signInWithCredential(AuthCredential c) async {
    recibida = c;
    return _CredencialFalsa();
  }
}

class _CredencialFalsa extends Fake implements UserCredential {}

class _GoogleFalso extends GoogleSignInPlatform {
  GoogleSignInException? fallo;
  @override
  Future<void> init(InitParameters params) async {}
  @override
  Future<AuthenticationResults> authenticate(AuthenticateParameters p) async {
    if (fallo != null) throw fallo!;
    return const AuthenticationResults(
        user: GoogleSignInUserData(id: 'g', email: 'ana@ejemplo.com'),
        authenticationTokens: AuthenticationTokenData(idToken: 'ficha'));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late ProveedorFalso falso;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await progreso.cargar();
    falso = ProveedorFalso();
    cuenta.usar(falso);
  });
  tearDown(() => cuenta.usar(null));

  Future<void> abrir(WidgetTester t) async {
    await t.pumpWidget(const MaterialApp(home: PantallaCuenta()));
    await t.pumpAndSettle();
  }

  Finder campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

  test('si Firebase falla o no está configurado, la app sigue sin login',
      () async {
    await cuenta.iniciar(() async => throw StateError('sin red'));
    expect(cuenta.disponible, isFalse);
    await cuenta.iniciar(() async => null);
    expect(cuenta.disponible, isFalse);
    expect(cuenta.entrarConGoogle(), throwsA(isA<ErrorCuenta>()));
  });

  test('Google se ofrece en Android y no en Windows', () {
    final p = CuentaFirebase(_AuthFalso());
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(p.admiteGoogle, isTrue);
    expect(opcionesFirebase!.appId, contains(':android:'));
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(p.admiteGoogle, isFalse);
    expect(opcionesFirebase!.appId, contains(':web:'));
    debugDefaultTargetPlatformOverride = null;
  });

  test('en Android, Google entra sin pasar por el navegador', () async {
    final google = _GoogleFalso();
    GoogleSignInPlatform.instance = google;
    final auth = _AuthFalso();
    final p = CuentaFirebase(auth);
    await p.entrarConGoogle();
    expect((auth.recibida as OAuthCredential).idToken, 'ficha');

    auth.recibida = null;
    google.fallo = const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled);
    await expectLater(
        p.entrarConGoogle(),
        throwsA(isA<ErrorCuenta>().having((e) => e.mensaje, 'mensaje',
            contains('antes de terminar'))));
    expect(auth.recibida, isNull);
  });

  test('no lanza dos accesos a la vez', () async {
    falso.pausa = Completer<void>();
    final uno = cuenta.entrarConGoogle();
    await cuenta.entrarConGoogle();
    expect(falso.llamadas, ['google']);
    falso.pausa!.complete();
    await uno;
    expect(cuenta.ocupada, isFalse);
  });

  test('un fallo inesperado no enseña detalles internos', () async {
    falso.fallo = StateError('detalle interno');
    await expectLater(
        cuenta.entrarConGoogle(),
        throwsA(isA<ErrorCuenta>()
            .having((e) => e.mensaje, 'mensaje', isNot(contains('interno')))));
    expect(cuenta.ocupada, isFalse);
  });

  test('el error no revela si el correo tiene cuenta', () {
    expect(mensajeDeError('user-not-found'), mensajeDeError('wrong-password'));
    expect(mensajeDeError('codigo-nuevo'), isNotEmpty);
  });

  testWidgets('entra con Google y cierra sesión', (t) async {
    await abrir(t);
    await t.tap(find.text('Continuar con Google'));
    await t.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    await t.tap(find.text('Cerrar sesión'));
    await t.pumpAndSettle();
    expect(cuenta.usuario, isNull);
    expect(find.text('Inicia sesión'), findsOneWidget);
  });

  testWidgets('sin soporte de Google solo ofrece el correo', (t) async {
    cuenta.usar(ProveedorFalso(admiteGoogle: false));
    await abrir(t);
    expect(find.text('Continuar con Google'), findsNothing);
    expect(campo('Correo'), findsOneWidget);
  });

  testWidgets('valida el correo y la contraseña antes de crear', (t) async {
    await abrir(t);
    await t.tap(find.text('Crear una cuenta nueva'));
    await t.pumpAndSettle();
    await t.enterText(campo('Correo'), 'ana');
    await t.enterText(campo('Contraseña'), 'corta');
    await t.tap(find.text('Crear cuenta'));
    await t.pumpAndSettle();
    expect(find.text('Escribe un correo válido'), findsOneWidget);
    expect(find.text('Usa al menos 8 caracteres'), findsOneWidget);
    expect(falso.llamadas, isEmpty);

    await t.enterText(campo('Correo'), ' ana@ejemplo.com ');
    await t.enterText(campo('Contraseña'), 'clave-de-prueba');
    await t.tap(find.text('Crear cuenta'));
    await t.pumpAndSettle();
    expect(falso.llamadas, ['crear ana@ejemplo.com']);
    expect(find.textContaining('Correo sin verificar'), findsOneWidget);
  });

  testWidgets('muestra el error y permite recuperar la contraseña', (t) async {
    await abrir(t);
    falso.fallo = const ErrorCuenta('Correo o contraseña incorrectos.');
    await t.enterText(campo('Correo'), 'ana@ejemplo.com');
    await t.enterText(campo('Contraseña'), 'mala');
    await t.tap(find.text('Entrar'));
    await t.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);

    falso.fallo = null;
    await t.tap(find.text('Olvidé mi contraseña'));
    await t.pumpAndSettle();
    expect(falso.llamadas.last, 'recuperar ana@ejemplo.com');
    expect(find.textContaining('Si ese correo tiene cuenta'), findsOneWidget);
  });

  testWidgets('al entrar vuelve al perfil con un saludo', (t) async {
    t.view.physicalSize = const Size(1200, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.tap(find.byTooltip('Perfil'));
    await t.pumpAndSettle();
    await t.tap(find.text('Iniciar sesión'));
    await t.pumpAndSettle();

    // Un fallo no saca de la pantalla.
    falso.fallo = const ErrorCuenta('No hay conexión a internet.');
    await t.tap(find.text('Continuar con Google'));
    await t.pumpAndSettle();
    expect(find.byType(PantallaCuenta), findsOneWidget);

    falso.fallo = null;
    await t.tap(find.text('Continuar con Google'));
    await t.pumpAndSettle();
    expect(find.byType(PantallaCuenta), findsNothing);
    expect(find.text('Tu perfil'), findsOneWidget);
    expect(find.text('¡Hola, Ana!'), findsOneWidget);

    // Con la sesión ya iniciada, la pantalla se queda abierta.
    await t.tap(find.text('Tu cuenta'));
    await t.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('eliminar la cuenta pide confirmación y la contraseña', (t) async {
    await abrir(t);
    falso._c.add(
        const Usuario(id: 'c', correo: 'ana@ejemplo.com', conClave: true));
    await t.pumpAndSettle();
    await t.tap(find.text('Eliminar cuenta'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(falso.llamadas, isEmpty);

    await t.tap(find.text('Eliminar cuenta'));
    await t.pumpAndSettle();
    // Sin contraseña no se puede seguir.
    await t.tap(find.text('Eliminar'));
    await t.pumpAndSettle();
    expect(falso.llamadas, isEmpty);

    // Con una mala no se elimina nada.
    falso.fallo = const ErrorCuenta('La contraseña no es correcta.');
    await t.enterText(find.byType(TextField), 'mala');
    await t.pumpAndSettle();
    await t.tap(find.text('Eliminar'));
    await t.pumpAndSettle();
    expect(falso.llamadas, ['confirmar mala']);
    expect(find.text('La contraseña no es correcta.'), findsOneWidget);
    expect(cuenta.usuario, isNotNull);

    falso
      ..fallo = null
      ..llamadas.clear();
    await t.tap(find.text('Eliminar cuenta'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'secreta');
    await t.pumpAndSettle();
    await t.tap(find.text('Eliminar'));
    await t.pumpAndSettle();
    expect(falso.llamadas, ['confirmar secreta', 'eliminar']);
    expect(find.textContaining('Cuenta eliminada'), findsOneWidget);
    expect(cuenta.usuario, isNull);
  });

  testWidgets('con Google no pide contraseña para eliminar', (t) async {
    await abrir(t);
    falso._c.add(const Usuario(id: 'g', nombre: 'Ana'));
    await t.pumpAndSettle();
    await t.tap(find.text('Eliminar cuenta'));
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await t.tap(find.text('Eliminar'));
    await t.pumpAndSettle();
    expect(falso.llamadas, ['confirmar null', 'eliminar']);
  });

  testWidgets('cabe en un móvil pequeño', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await abrir(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('el perfil solo ofrece el login si está disponible', (t) async {
    t.view.physicalSize = const Size(1200, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.tap(find.byTooltip('Perfil'));
    await t.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    cuenta.usar(null);
    await t.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsNothing);
  });
}
