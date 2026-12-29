import 'package:cloud_firestore/cloud_firestore.dart';
import 'fusion.dart';
import 'nube.dart';

/// Guarda cada jugador en `jugadores/{uid}`. Las reglas de `firestore.rules`
/// impiden leer o escribir el de otro.
class NubeFirestore implements AlmacenNube {
  NubeFirestore(this._db);
  final FirebaseFirestore _db;

  static const _limite = Duration(seconds: 15);

  @override
  Future<void> actualizar(String uid, Datos? Function(Datos? actual) cambio) {
    final doc = _db.collection('jugadores').doc(uid);
    return _db.runTransaction((t) async {
      final nuevo = cambio((await t.get(doc)).data());
      if (nuevo == null) return;
      t.set(doc, {...nuevo, 'actualizado': FieldValue.serverTimestamp()});
    }, timeout: _limite).timeout(_limite + const Duration(seconds: 5));
  }

  // En transacción: sin conexión falla, en vez de quedar pendiente y borrar
  // más tarde sin avisar.
  @override
  Future<void> borrar(String uid) => _db
      .runTransaction(
          (t) async => t.delete(_db.collection('jugadores').doc(uid)),
          timeout: _limite)
      .timeout(_limite + const Duration(seconds: 5));
}
