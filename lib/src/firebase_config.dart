import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Datos de Númina en Firebase (Configuración del proyecto → Tus apps).
///
/// Identifican el proyecto y son públicos: viajan en la web. No son una clave
/// secreta; quien protege las cuentas es Firebase. Nunca poner aquí una clave
/// de cuenta de servicio.
const _apiKey = 'AIzaSyD7QVI1XMuR037HdaSzSpVkDII31gGY5Pk';
const _authDomain = 'testeo-77037.firebaseapp.com';
const _projectId = 'testeo-77037';
const _appWeb = '1:196097605432:web:213ee86921134b351ccbcd';
const _appAndroid = '1:196097605432:android:a9a6856d7526ecd61ccbcd';
const _messagingSenderId = '196097605432';

/// Cliente web de Google del proyecto: Android lo usa para pedir una sesión que
/// Firebase acepte.
const clienteGoogle =
    '196097605432-q2tmf7b8rirdhigha86rvm1tkir4pad5.apps.googleusercontent.com';

/// Null mientras no se rellenen los datos: la app funciona sin login.
FirebaseOptions? get opcionesFirebase => _apiKey.isEmpty
    ? null
    : FirebaseOptions(
        apiKey: _apiKey,
        authDomain: _authDomain,
        projectId: _projectId,
        appId: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? _appAndroid
            : _appWeb,
        messagingSenderId: _messagingSenderId,
      );
