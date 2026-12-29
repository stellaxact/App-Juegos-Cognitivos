import 'package:firebase_core/firebase_core.dart';

/// Datos de la app web en Firebase (Configuración del proyecto → Tus apps).
///
/// Identifican el proyecto y son públicos: viajan en la web. No son una clave
/// secreta; quien protege las cuentas es Firebase. Nunca poner aquí una clave
/// de cuenta de servicio.
const _apiKey = 'AIzaSyD7QVI1XMuR037HdaSzSpVkDII31gGY5Pk';
const _authDomain = 'testeo-77037.firebaseapp.com';
const _projectId = 'testeo-77037';
const _appId = '1:196097605432:web:213ee86921134b351ccbcd';
const _messagingSenderId = '196097605432';

/// Null mientras no se rellenen los datos: la app funciona sin login.
FirebaseOptions? get opcionesFirebase => _apiKey.isEmpty
    ? null
    : const FirebaseOptions(
        apiKey: _apiKey,
        authDomain: _authDomain,
        projectId: _projectId,
        appId: _appId,
        messagingSenderId: _messagingSenderId,
      );
