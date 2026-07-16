import 'package:cloud_firestore/cloud_firestore.dart';

class ClaseInfo {
  final String id;
  final String nombre;
  final int grupo;
  ClaseInfo({required this.id, required this.nombre, required this.grupo});
}

class TareasService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // =========================================================
  // CREAR TAREA
  // =========================================================
  Future<void> crearTarea({
    required String titulo,
    required String descripcion,
    required DateTime fechaVencimiento,
    required String claseId,
  }) async {
    await _firestore.collection("tareas").add({
      "titulo": titulo,
      "descripcion": descripcion,
      "fechaVencimiento": DateTime.utc(fechaVencimiento.year, fechaVencimiento.month, fechaVencimiento.day, 23, 59, 59),
      "claseId": claseId,
      "fechaCreacion": FieldValue.serverTimestamp(),
    });
  }
  // =========================================================
  // ELIMINAR TAREA
  // =========================================================
  Future<void> eliminarTarea(String tareaId) async {
    await _firestore.collection("tareas").doc(tareaId).delete();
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
  Stream<QuerySnapshot> obtenerTareasPorClases(List<String> clases) {
    if (clases.isEmpty) return const Stream.empty(); 
    
    return _firestore
        .collection("tareas")
        .where("claseId", whereIn: clases)
        .snapshots();
  }
}