import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'cuenta.dart';
import 'fusion.dart';
import 'progreso.dart';

final nube = Nube();

/// Un documento por jugador. En la app es Firestore; en las pruebas, uno falso.
abstract interface class AlmacenNube {
  /// Lee el documento de [uid] y guarda lo que devuelva [cambio], de forma
  /// atómica. [cambio] puede ejecutarse varias veces; null = no escribir.
  Future<void> actualizar(String uid, Datos? Function(Datos? actual) cambio);

  /// Elimina el documento de [uid].
  Future<void> borrar(String uid);
}

enum EstadoNube { inactiva, guardando, guardada, pendiente }

/// Mantiene el progreso igual en el dispositivo y en la nube. El juego siempre
/// lee del dispositivo: sin conexión se sigue jugando y se guarda después.
class Nube extends ChangeNotifier {
  Nube({
    this.pausa = const Duration(seconds: 4),
    this.reintento = const Duration(seconds: 30),
  });

  /// Espera para juntar varios cambios seguidos en una sola escritura.
  final Duration pausa;
  final Duration reintento;

  static const _claveDueno = 'nube_dueno';
  static const _claveBase = 'nube_base';
  static const _claveEnvio = 'nube_envio';

  AlmacenNube? _almacen;
  AppLifecycleListener? _ciclo;
  Timer? _espera;
  Future<void>? _enCurso;
  bool _repetir = false;
  bool _borrando = false;
  String? _uid;
  EstadoNube estado = EstadoNube.inactiva;

  void usar(AlmacenNube? almacen) {
    detener();
    _almacen = almacen;
    if (almacen == null) return;
    cuenta.addListener(_alCambiarCuenta);
    progreso.addListener(_alCambiarProgreso);
    cuenta.antesDeSalir = sincronizar;
    cuenta.alEliminar = _eliminar;
    // Al ocultar o cerrar la app no se espera a la pausa.
    _ciclo = AppLifecycleListener(onHide: () {
      if (_espera?.isActive ?? false) sincronizar();
    });
    _alCambiarCuenta();
  }

  void detener() {
    cuenta.removeListener(_alCambiarCuenta);
    progreso.removeListener(_alCambiarProgreso);
    cuenta.antesDeSalir = null;
    cuenta.alEliminar = null;
    _ciclo?.dispose();
    _ciclo = null;
    _espera?.cancel();
    _almacen = null;
    _uid = null;
    _poner(EstadoNube.inactiva);
  }

  void _poner(EstadoNube e) {
    if (estado == e) return;
    estado = e;
    notifyListeners();
  }

  void _alCambiarCuenta() {
    final uid = cuenta.usuario?.id;
    if (uid == _uid) return;
    _uid = uid;
    _espera?.cancel();
    if (uid == null) {
      _poner(EstadoNube.inactiva);
    } else {
      sincronizar();
    }
  }

  void _alCambiarProgreso() {
    if (_uid == null) return;
    // Con una sincronización en marcha, ella misma ve los cambios al acabar.
    if (_enCurso != null) return;
    _programar(pausa);
  }

  void _programar(Duration cuando) {
    _espera?.cancel();
    _espera = Timer(cuando, sincronizar);
  }

  /// Sincroniza ahora. No falla: si no se puede, lo deja pendiente.
  Future<void> sincronizar() {
    _espera?.cancel();
    if (_almacen == null || _uid == null || _borrando) return Future.value();
    _repetir = true;
    return _enCurso ??= _bucle().whenComplete(() => _enCurso = null);
  }

  /// Borra el progreso de la nube y después la cuenta. Mientras tanto no se
  /// sincroniza, para no volver a crear lo borrado.
  Future<void> _eliminar(Future<void> Function() eliminarCuenta) async {
    final uid = _uid;
    final almacen = _almacen;
    if (uid == null || almacen == null) return eliminarCuenta();
    _borrando = true;
    try {
      _espera?.cancel();
      await _enCurso;
      await almacen.borrar(uid);
      await eliminarCuenta();
      _uid = null;
      _espera?.cancel();
      final p = await SharedPreferences.getInstance();
      // Lo que queda aquí vuelve a ser progreso sin cuenta.
      await Future.wait(
          [_claveDueno, _claveBase, _claveEnvio].map(p.remove));
      _poner(EstadoNube.inactiva);
    } finally {
      _borrando = false;
      // Si algo falló, la cuenta sigue: se vuelve a guardar su progreso.
      if (_uid != null) unawaited(sincronizar());
    }
  }

  Future<void> _bucle() async {
    _poner(EstadoNube.guardando);
    try {
      while (_repetir) {
        _repetir = false;
        final uid = _uid;
        final almacen = _almacen;
        if (uid == null || almacen == null) return;
        if (await _una(uid, almacen)) _repetir = true;
      }
      if (_uid != null) _poner(EstadoNube.guardada);
    } catch (e) {
      debugPrint('Progreso sin guardar en la nube: $e');
      if (_uid != null) {
        _poner(EstadoNube.pendiente);
        _programar(reintento);
      }
    }
  }

  /// Devuelve true si el progreso cambió mientras se guardaba.
  Future<bool> _una(String uid, AlmacenNube almacen) async {
    final p = await SharedPreferences.getInstance();
    await _cambiarDueno(p, uid);

    final base = _leer(p.getString(_claveBase));
    final anterior = _leer(p.getString(_claveEnvio));
    final local = progreso.exportar();
    final id = const Uuid().v4();
    var fusionado = local;
    var enviado = false;
    await almacen.actualizar(uid, (actual) {
      final envios = switch (actual?['envios']) {
        final List<Object?> l => l.whereType<String>().toList(),
        _ => <String>[],
      };
      // El envío anterior llegó, pero no nos enteramos: sus cambios ya están
      // contados y no hay que sumarlos otra vez.
      final llego = anterior != null && envios.contains(anterior['id']);
      fusionado = fusionar(
        base: llego ? _mapa(anterior['datos']) : base,
        local: local,
        nube: actual,
      );
      enviado = actual == null || !_igual(fusionado, normalizar(actual));
      if (!enviado) return null;
      // Se anota antes de escribir, por si se pierde la respuesta.
      unawaited(p.setString(
          _claveEnvio, jsonEncode({'id': id, 'datos': local})));
      final desde = envios.length > 9 ? envios.length - 9 : 0;
      return {
        ...fusionado,
        'envios': [...envios.skip(desde), id],
      };
    });

    // Lo jugado mientras se guardaba se conserva encima de lo fusionado.
    final ahora = progreso.exportar();
    final resultado = fusionar(base: local, local: ahora, nube: fusionado);
    final escrituras = [
      p.setString(_claveBase, jsonEncode(fusionado)),
      p.setString(_claveDueno, uid),
      p.remove(_claveEnvio),
      if (!_igual(resultado, ahora)) progreso.importar(resultado),
    ];
    await Future.wait(escrituras);
    return !_igual(resultado, fusionado);
  }

  /// El progreso de otra cuenta se aparta, y vuelve cuando ella entre aquí.
  /// El de quien jugaba sin cuenta pasa a la primera que inicie sesión.
  Future<void> _cambiarDueno(SharedPreferences p, String uid) async {
    final dueno = p.getString(_claveDueno);
    if (dueno == uid) return;
    final guardado = _leer(p.getString('nube_respaldo_$uid'));
    if (dueno == null && guardado == null) return;
    final respaldo = jsonEncode({
      'datos': progreso.exportar(),
      'base': _leer(p.getString(_claveBase)),
      'envio': _leer(p.getString(_claveEnvio)),
    });
    final envio = _mapa(guardado?['envio']);
    final datos = _mapa(guardado?['datos']);
    await Future.wait([
      if (dueno != null) p.setString('nube_respaldo_$dueno', respaldo),
      progreso.importar(dueno == null
          ? fusionar(local: progreso.exportar(), nube: datos)
          : datos ?? const {}),
      p.setString(_claveBase,
          jsonEncode(normalizar(_mapa(guardado?['base'])))),
      envio == null
          ? p.remove(_claveEnvio)
          : p.setString(_claveEnvio, jsonEncode(envio)),
      p.setString(_claveDueno, uid),
      p.remove('nube_respaldo_$uid'),
    ]);
  }

  static bool _igual(Datos a, Datos b) => jsonEncode(a) == jsonEncode(b);

  static Datos? _mapa(Object? v) => v is Map<String, Object?> ? v : null;

  static Datos? _leer(String? texto) {
    if (texto == null) return null;
    try {
      return _mapa(jsonDecode(texto));
    } on FormatException {
      return null;
    }
  }
}
