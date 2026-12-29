import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'cuenta.dart';
import 'firebase_config.dart';
import 'nube.dart';
import 'nube_firestore.dart';

/// Null si Firebase no está configurado.
Future<ProveedorCuenta?> crearProveedorFirebase() async {
  final opciones = opcionesFirebase;
  if (opciones == null) return null;
  await Firebase.initializeApp(options: opciones);
  nube.usar(NubeFirestore(FirebaseFirestore.instance));
  return CuentaFirebase(FirebaseAuth.instance);
}

class CuentaFirebase implements ProveedorCuenta {
  CuentaFirebase(this._auth);
  final FirebaseAuth _auth;

  @override
  Stream<Usuario?> get cambios => _auth.userChanges().map((u) => u == null
      ? null
      : Usuario(
          id: u.uid,
          nombre: u.displayName,
          correo: u.email,
          foto: fotoSegura(u.photoURL),
          correoVerificado: u.emailVerified,
          conClave: u.providerData.any((p) => p.providerId == 'password'),
        ));

  /// En Windows Firebase no ofrece Google.
  @override
  bool get admiteGoogle =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> entrarConGoogle() => _traducir(() async {
        if (kIsWeb) {
          await _auth.signInWithPopup(GoogleAuthProvider()
            ..setCustomParameters({'prompt': 'select_account'}));
        } else {
          await _auth.signInWithCredential(await _credencialGoogle());
        }
      });

  static Future<void>? _googleListo;

  /// Selector de cuentas de Android. No se usa signInWithProvider porque pasa
  /// por el navegador, que puede perder la sesión al volver ("missing initial
  /// state").
  Future<AuthCredential> _credencialGoogle() async {
    final google = GoogleSignInPlatform.instance;
    try {
      await (_googleListo ??=
          google.init(const InitParameters(serverClientId: clienteGoogle)));
      final r = await google.authenticate(const AuthenticateParameters());
      return GoogleAuthProvider.credential(
          idToken: r.authenticationTokens.idToken);
    } on GoogleSignInException catch (e) {
      debugPrint('Google no completó el acceso: ${e.code.name}');
      throw ErrorCuenta(mensajeDeError(e.code.name));
    }
  }

  @override
  Future<void> entrarConCorreo(String correo, String clave) =>
      _traducir(() => _auth.signInWithEmailAndPassword(
          email: correo, password: clave));

  @override
  Future<void> crearConCorreo(String correo, String clave) =>
      _traducir(() async {
        final c = await _auth.createUserWithEmailAndPassword(
            email: correo, password: clave);
        // La cuenta ya existe aunque falle el envío del correo.
        try {
          await c.user?.sendEmailVerification();
        } on FirebaseAuthException catch (e) {
          debugPrint('No se envió la verificación: ${e.code}');
        }
      });

  @override
  Future<void> recuperarClave(String correo) => _traducir(() async {
        try {
          await _auth.sendPasswordResetEmail(email: correo);
        } on FirebaseAuthException catch (e) {
          // No revelar si un correo tiene cuenta.
          if (e.code != 'user-not-found') rethrow;
        }
      });

  @override
  Future<void> salir() => _traducir(_auth.signOut);

  User get _actual =>
      _auth.currentUser ??
      (throw const ErrorCuenta('Vuelve a iniciar sesión e inténtalo.'));

  @override
  Future<void> confirmar(String? clave) => _traducir(() async {
        final u = _actual;
        if (clave == null) {
          await (kIsWeb
              ? u.reauthenticateWithPopup(GoogleAuthProvider())
              : u.reauthenticateWithCredential(await _credencialGoogle()));
          return;
        }
        try {
          await u.reauthenticateWithCredential(EmailAuthProvider.credential(
              email: u.email ?? '', password: clave));
        } on FirebaseAuthException catch (e) {
          if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
            throw const ErrorCuenta('La contraseña no es correcta.');
          }
          rethrow;
        }
      });

  @override
  Future<void> eliminar() => _traducir(() => _actual.delete());

  Future<void> _traducir(Future<void> Function() accion) async {
    try {
      await accion();
    } on FirebaseAuthException catch (e) {
      throw ErrorCuenta(mensajeDeError(e.code));
    }
  }
}

/// Solo https: una foto sin cifrar no se carga.
String? fotoSegura(String? url) =>
    url != null && Uri.tryParse(url)?.scheme == 'https' ? url : null;

String mensajeDeError(String codigo) => switch (codigo) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'Correo o contraseña incorrectos.',
      'invalid-email' => 'Ese correo no es válido.',
      'email-already-in-use' =>
        'Ese correo ya tiene cuenta. Prueba a iniciar sesión.',
      'weak-password' => 'La contraseña es demasiado débil.',
      'account-exists-with-different-credential' =>
        'Ese correo ya usa otra forma de entrar.',
      'user-mismatch' => 'Elige la misma cuenta con la que has entrado.',
      'requires-recent-login' => 'Vuelve a iniciar sesión e inténtalo.',
      'user-disabled' => 'Esta cuenta está desactivada.',
      'too-many-requests' =>
        'Demasiados intentos. Espera unos minutos y prueba de nuevo.',
      'network-request-failed' => 'No hay conexión a internet.',
      'popup-closed-by-user' ||
      'cancelled-popup-request' ||
      'canceled' =>
        'Cerraste la ventana de Google antes de terminar.',
      'providerConfigurationError' =>
        'Google no está disponible en este móvil. Entra con tu correo.',
      'popup-blocked' =>
        'El navegador bloqueó la ventana de Google. Permítela e inténtalo.',
      'operation-not-allowed' ||
      'unauthorized-domain' =>
        'Esta forma de entrar no está activada.',
      _ => 'No se pudo completar. Inténtalo de nuevo.',
    };
