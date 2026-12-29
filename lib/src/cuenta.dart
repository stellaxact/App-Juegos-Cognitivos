import 'dart:async';
import 'package:flutter/foundation.dart';

final cuenta = Cuenta();

class Usuario {
  const Usuario({
    required this.id,
    this.nombre,
    this.correo,
    this.foto,
    this.correoVerificado = false,
    this.conClave = false,
  });

  final String id;
  final String? nombre;
  final String? correo;

  /// Dirección https de la foto de perfil.
  final String? foto;
  final bool correoVerificado;

  /// Entra con contraseña; si no, con Google.
  final bool conClave;
}

/// Fallo con un mensaje que se puede enseñar al jugador.
class ErrorCuenta implements Exception {
  const ErrorCuenta(this.mensaje);
  final String mensaje;
}

/// Servicio que identifica al jugador. En la app es Firebase; en las pruebas,
/// uno falso.
abstract interface class ProveedorCuenta {
  /// Emite el usuario actual al suscribirse y en cada cambio.
  Stream<Usuario?> get cambios;
  bool get admiteGoogle;
  Future<void> entrarConGoogle();
  Future<void> entrarConCorreo(String correo, String clave);
  Future<void> crearConCorreo(String correo, String clave);
  Future<void> recuperarClave(String correo);
  Future<void> salir();

  /// Comprueba de nuevo que quien está delante es el dueño de la cuenta.
  Future<void> confirmar(String? clave);

  /// Elimina la cuenta actual para siempre.
  Future<void> eliminar();
}

/// Sesión del jugador. Es opcional: sin ella todo el juego sigue disponible.
class Cuenta extends ChangeNotifier {
  ProveedorCuenta? _proveedor;
  StreamSubscription<Usuario?>? _sub;
  Usuario? usuario;
  bool ocupada = false;

  /// Última oportunidad de guardar antes de cerrar la sesión.
  Future<void> Function()? antesDeSalir;

  /// Borra los datos de la nube y luego ejecuta la acción, que elimina la
  /// cuenta. En ese orden: sin cuenta ya no habría permiso para borrarlos.
  Future<void> Function(Future<void> Function() eliminarCuenta)? alEliminar;

  bool get disponible => _proveedor != null;
  bool get admiteGoogle => _proveedor?.admiteGoogle ?? false;

  /// Conecta el proveedor. Si no está configurado o falla, no hay login.
  Future<void> iniciar(Future<ProveedorCuenta?> Function() crear) async {
    try {
      usar(await crear());
    } catch (e) {
      debugPrint('Login no disponible: $e');
      usar(null);
    }
  }

  void usar(ProveedorCuenta? proveedor) {
    _sub?.cancel();
    _proveedor = proveedor;
    usuario = null;
    _sub = proveedor?.cambios.listen((u) {
      usuario = u;
      notifyListeners();
    }, onError: (Object _) {});
    notifyListeners();
  }

  Future<void> entrarConGoogle() => _hacer((p) => p.entrarConGoogle());

  Future<void> entrarConCorreo(String correo, String clave) =>
      _hacer((p) => p.entrarConCorreo(correo.trim(), clave));

  Future<void> crearConCorreo(String correo, String clave) =>
      _hacer((p) => p.crearConCorreo(correo.trim(), clave));

  Future<void> recuperarClave(String correo) =>
      _hacer((p) => p.recuperarClave(correo.trim()));

  Future<void> salir() => _hacer((p) async {
        // Sin conexión no se espera: lo pendiente se guarda al volver a entrar.
        await antesDeSalir
            ?.call()
            .timeout(const Duration(seconds: 5), onTimeout: () {});
        await p.salir();
      });

  /// Elimina la cuenta y su progreso en la nube. El de este dispositivo queda.
  Future<void> eliminar([String? clave]) => _hacer((p) async {
        await p.confirmar(clave);
        Future<void> borrarCuenta() async {
          await p.eliminar();
          usuario = null;
        }

        final conDatos = alEliminar;
        await (conDatos == null ? borrarCuenta() : conDatos(borrarCuenta));
      });

  Future<void> _hacer(Future<void> Function(ProveedorCuenta p) accion) async {
    final p = _proveedor;
    if (p == null) {
      throw const ErrorCuenta('El inicio de sesión no está disponible.');
    }
    if (ocupada) return;
    ocupada = true;
    notifyListeners();
    try {
      await accion(p);
    } on ErrorCuenta {
      rethrow;
    } catch (_) {
      throw const ErrorCuenta('Algo salió mal. Inténtalo de nuevo.');
    } finally {
      ocupada = false;
      notifyListeners();
    }
  }
}
