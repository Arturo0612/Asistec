import 'package:cloud_firestore/cloud_firestore.dart';

class ClaseAsistenciaInfo {
  final String id;
  final String nombre;
  final String grupo;

  ClaseAsistenciaInfo({required this.id, required this.nombre, required this.grupo});
}

class AsistenciaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =========================================================
  // FUNCIONES DEL MAESTRO
  // =========================================================
  Future<List<ClaseAsistenciaInfo>> obtenerClasesMaestro(String maestroId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection("clases")
          .where("maestroId", isEqualTo: maestroId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ClaseAsistenciaInfo(
          id: doc.id,
          nombre: data["nombre"] ?? "Sin nombre",
          grupo: data["grupo"].toString(),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<String> iniciarSesionAsistencia(String claseId) async {
    String fecha = DateTime.now().toIso8601String().split('T')[0];
    String sesionId = "${claseId}_$fecha";

    await _firestore.collection("sesionesAsistencia").doc(sesionId).set({
      "claseId": claseId,
      "fecha": Timestamp.fromDate(DateTime.now()),
      "activa": true,
      "fechaCreacion": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return sesionId;
  }

  Future<void> cerrarSesionAsistencia(String sesionId) async {
    await _firestore.collection("sesionesAsistencia").doc(sesionId).update({
      "activa": false,
    });
  }

  // =========================================================
  // FUNCIONES DEL ALUMNO
  // =========================================================
  Future<String> registrarAsistenciaAlumno({
    required String sesionId,
    required String estudianteId,
  }) async {
    try {
      DocumentSnapshot sesionDoc = await _firestore.collection("sesionesAsistencia").doc(sesionId).get();
      
      if (!sesionDoc.exists) return "Código QR inválido.";
      
      if (sesionDoc.get("activa") == false) return "Asistencia cerrada por el maestro.";

      String claseId = sesionDoc.get("claseId");
      Timestamp fechaSesion = sesionDoc.get("fecha");

      QuerySnapshot inscripcionQuery = await _firestore
          .collection("estudiantes")
          .doc(estudianteId)
          .collection("inscripciones")
          .where("claseId", isEqualTo: claseId)
          .limit(1)
          .get();

      if (inscripcionQuery.docs.isEmpty) {
        return "Acceso denegado: No estás inscrito en esta clase.";
      }

      
      String asistenciaId = "${sesionId}_$estudianteId";
      DocumentSnapshot asistenciaDoc = await _firestore.collection("asistencias").doc(asistenciaId).get();
      
      if (asistenciaDoc.exists) return "Ya registraste tu asistencia el día de hoy.";

      
      await _firestore.collection("asistencias").doc(asistenciaId).set({
        "id": asistenciaId,
        "sesionId": sesionId,
        "claseId": claseId,
        "fecha": fechaSesion,
        "estudianteId": estudianteId,
        "timestamp": FieldValue.serverTimestamp(),
      });

      return "¡Asistencia registrada exitosamente!";
    } catch (e) {
      return "Error al registrar asistencia: $e";
    }
  }
}