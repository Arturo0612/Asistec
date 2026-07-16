import 'package:cloud_firestore/cloud_firestore.dart';

class TemarioService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> agregarTema({
    required String claseId,
    required String titulo,
    required DateTime fecha,
  }) async {
    await _db.collection("temario").add({
      "claseId": claseId,
      "titulo": titulo,
      "fecha": Timestamp.fromDate(fecha),
      "creado": FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> obtenerTemario(String claseId) {
    return _db
        .collection("temario")
        .where("claseId", isEqualTo: claseId)
        .snapshots();
  }

  Future<void> eliminarTema(String id) async {
    await _db.collection("temario").doc(id).delete();
  }
}
