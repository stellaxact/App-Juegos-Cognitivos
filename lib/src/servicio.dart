import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final servicio = Servicio();

class Servicio extends ChangeNotifier {
  WebSocketChannel? _channel;
  final _eventosController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get eventos => _eventosController.stream;

  String? idCuenta;
  Map<String, dynamic>? cuenta;
  bool enLinea = false;

  Future<void> iniciar() async {
    final prefs = await SharedPreferences.getInstance();
    idCuenta = prefs.getString('cuentaAnonimaId');
    if (idCuenta == null) {
      idCuenta = const Uuid().v4();
      await prefs.setString('cuentaAnonimaId', idCuenta!);
    }
  }

  Future<List<Map<String, dynamic>>> top(String orden) async {
    return [];
  }

  void conectar() {
    enLinea = true;
    notifyListeners();
  }

  void enviar(Map<String, dynamic> msg) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode(msg));
    }
  }

  Future<void> sincronizar() async {
    notifyListeners();
  }
}
