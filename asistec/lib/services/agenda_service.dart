import 'package:cloud_firestore/cloud_firestore.dart';

class ClaseInfo {
  final String id;
  final String nombre;
  final int grupo;
  ClaseInfo({required this.id, required this.nombre, required this.grupo});
}

class AgendaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // =========================================================
  // CREAR EVENTO
  // =========================================================
  Future<void> crearEvento({
    required String titulo,
    required String tipoEvento,
    required DateTime fecha,
    required String maestroUid,
    required String claseId,
  }) async {
    await _firestore.collection("agenda").add({
      "titulo": titulo,
      "tipo": tipoEvento,
      "fechaEvento": DateTime.utc(fecha.year, fecha.month, fecha.day, 12, 0, 0),
      "claseId": claseId, 
      "fechaCreacion": FieldValue.serverTimestamp(),
    });
  }
  // =========================================================
  // ELIMINAR EVENTO
  // =========================================================
  Future<void> eliminarEvento(String eventoId) async {
    await _firestore.collection("agenda").doc(eventoId).delete();
  }
  // =========================================================
  // CLASES DEL ALUMNO
  // =========================================================
  Future<List<ClaseInfo>> obtenerClasesAlumno(String uidAlumno) async {
    try {
      QuerySnapshot inscripciones = await _firestore
          .collection("estudiantes")
          .doc(uidAlumno)
          .collection("inscripciones")
          .get();

      List<String> ids = inscripciones.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['claseId'] as String)
          .toList();

      if (ids.isEmpty) return [];

      QuerySnapshot clasesSnapshot = await _firestore
          .collection("clases")
          .where(FieldPath.documentId, whereIn: ids)
          .get();

      return clasesSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ClaseInfo(
          id: doc.id,
          nombre: data["nombre"] ?? "Sin nombre",
          grupo: data["grupo"] is int 
              ? data["grupo"] 
              : int.tryParse(data["grupo"].toString()) ?? 0,
        );
      }).toList();
    } catch (e) {
      print("Error al obtener info de clases para alumno: $e");
      return [];
    }
  }

  // =========================================================
  // CLASES DEL MAESTRO
  // =========================================================
  Future<List<ClaseInfo>> obtenerClasesMaestroInfo(String maestroId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection("clases")
          .where("maestroId", isEqualTo: maestroId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ClaseInfo(
          id: doc.id, 
          nombre: data["nombre"] ?? "Sin nombre",
          grupo: data["grupo"] is int 
              ? data["grupo"] 
              : int.tryParse(data["grupo"].toString()) ?? 0,
        );
      }).toList();
    } catch (e) {
      print("Error al obtener clases maestro: $e");
      return [];
    }
  }

  // =========================================================
  // EVENTOS POR LISTA DE CLASES
  // =========================================================
  Stream<QuerySnapshot> obtenerEventosPorClases(List<String> clases) {
    if (clases.isEmpty) return const Stream.empty();
    return _firestore
        .collection("agenda")
        .where("claseId", whereIn: clases)
        .snapshots();
  }
}