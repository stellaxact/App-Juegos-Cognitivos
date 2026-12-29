import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'progreso.dart';

final servicio = Servicio();

/// Conexión opcional con el servidor. Sin él la app funciona en local.
class Servicio extends ChangeNotifier {
  Servicio({
    this.url = const String.fromEnvironment('NUMINA_URL',
        defaultValue: 'http://localhost:8080'),
    WebSocketChannel Function(Uri uri)? conector,
    this.espera = const Duration(seconds: 5),
  }) : conector = conector ?? WebSocketChannel.connect;

  final String url;
  final Duration espera;
  @visibleForTesting
  WebSocketChannel Function(Uri uri) conector;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  final _eventosController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get eventos => _eventosController.stream;

  String? idCuenta;
  Map<String, dynamic>? cuenta;

  /// Solo es `true` cuando el servidor ha respondido con `bienvenida`.
  bool enLinea = false;
  bool conectando = false;

  Future<void> iniciar() async {
    final prefs = await SharedPreferences.getInstance();
    idCuenta = prefs.getString('cuentaAnonimaId');
    if (idCuenta == null) {
      idCuenta = const Uuid().v4();
      await prefs.setString('cuentaAnonimaId', idCuenta!);
    }
  }

  /// Dirección del WebSocket, o null si no es válida o enviaría la cuenta sin
  /// cifrar a un equipo que no es el propio.
  static Uri? uriSocket(String url) {
    final base = Uri.tryParse(url);
    if (base == null || base.host.isEmpty) return null;
    final seguro = base.scheme == 'https' || base.scheme == 'wss';
    final plano = base.scheme == 'http' || base.scheme == 'ws';
    const locales = {'localhost', '127.0.0.1', '::1'};
    if (!seguro && !(plano && locales.contains(base.host))) return null;
    return base.replace(scheme: seguro ? 'wss' : 'ws', path: '/ws');
  }

  /// Top mundial. Vacío mientras no exista el endpoint `/api/top`.
  Future<List<Map<String, dynamic>>> top(String orden) async {
    return [];
  }

  Future<void> conectar() async {
    if (enLinea || conectando) return;
    final uri = uriSocket(url);
    if (uri == null) {
      _avisar('Dirección de servidor no válida o sin cifrar.');
      return;
    }
    conectando = true;
    notifyListeners();
    try {
      _soltar();
      final canal = conector(uri);
      _channel = canal;
      await canal.ready.timeout(espera);
      final bienvenida = Completer<void>();
      _sub = canal.stream.listen(
        (dato) {
          _recibir(dato);
          if (enLinea && !bienvenida.isCompleted) bienvenida.complete();
        },
        onError: (Object _) => _desconectar(),
        onDone: _desconectar,
        cancelOnError: true,
      );
      _identificar();
      await bienvenida.future.timeout(espera);
    } catch (_) {
      _soltar();
      _avisar('No se pudo conectar con el servidor. Inténtalo más tarde.');
    } finally {
      conectando = false;
      notifyListeners();
    }
  }

  void _identificar() => enviar({
        'tipo': 'identificar',
        'id': idCuenta,
        'nombre': progreso.nombreJugador,
      });

  /// Descarta lo que no sea un objeto JSON: la red no es de fiar.
  void _recibir(Object? dato) {
    if (dato is! String) return;
    final Object? mensaje;
    try {
      mensaje = jsonDecode(dato);
    } on FormatException {
      return;
    }
    if (mensaje is! Map<String, dynamic>) return;
    final datosCuenta = mensaje['cuenta'];
    if (datosCuenta is Map<String, dynamic>) cuenta = datosCuenta;
    if (mensaje['tipo'] == 'bienvenida') enLinea = true;
    _eventosController.add(mensaje);
    notifyListeners();
  }

  void _desconectar() {
    if (!enLinea) return;
    _soltar();
    _avisar('Se perdió la conexión con el servidor.');
    notifyListeners();
  }

  void _soltar() {
    _sub?.cancel();
    _sub = null;
    _channel?.sink.close();
    _channel = null;
    enLinea = false;
  }

  void _avisar(String mensaje) =>
      _eventosController.add({'tipo': 'error', 'mensaje': mensaje});

  void enviar(Map<String, dynamic> msg) =>
      _channel?.sink.add(jsonEncode(msg));

  Future<void> sincronizar() async {
    if (enLinea) _identificar();
    notifyListeners();
  }
}
