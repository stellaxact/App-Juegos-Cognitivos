import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket en memoria: guarda lo enviado y permite simular al servidor.
class CanalFalso implements WebSocketChannel {
  CanalFalso({this.daBienvenida = true, this.fallo});

  final bool daBienvenida;
  final Object? fallo;
  final entrada = StreamController<dynamic>();
  final enviados = <Map<String, dynamic>>[];

  void responder(Map<String, dynamic> m) => entrada.add(jsonEncode(m));

  List<Object?> get tipos => [for (final m in enviados) m['tipo']];

  @override
  Future<void> get ready async {
    if (fallo != null) throw fallo!;
  }

  @override
  Stream<dynamic> get stream => entrada.stream;

  @override
  late final WebSocketSink sink = _SalidaFalsa(this);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _SalidaFalsa implements WebSocketSink {
  _SalidaFalsa(this.canal);
  final CanalFalso canal;

  @override
  void add(dynamic dato) {
    final m = jsonDecode(dato as String) as Map<String, dynamic>;
    canal.enviados.add(m);
    if (m['tipo'] == 'identificar' && canal.daBienvenida) {
      canal.responder({
        'tipo': 'bienvenida',
        'cuenta': {'id': m['id'], 'elo': 1200},
      });
    }
  }

  @override
  Future<void> close([int? codigo, String? razon]) async {}

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
