import 'package:cloud_firestore/cloud_firestore.dart';

class AsistenciaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener los documentos de inscripción de una clase
  Stream<QuerySnapshot> obtenerInscripcionesDeClase(String claseId) {
    return _firestore
        .collectionGroup('inscripciones')
        .where('claseId', isEqualTo: claseId)
        .snapshots();
  }

  // Obtener los datos de los estudiantes usando una lista de IDs
  Stream<QuerySnapshot> obtenerEstudiantesPorIds(List<String> idsAlumnos) {
    if (idsAlumnos.isEmpty) {
      return const Stream.empty();
    }
    return _firestore
        .collection('estudiantes')
        .where(FieldPath.documentId, whereIn: idsAlumnos)
        .snapshots();
  }

  // Obtener las asistencias de un alumno en una clase
  Stream<QuerySnapshot> obtenerAsistenciasDeAlumno(String claseId, String estudianteId) {
    return _firestore
        .collection('asistencias')
        .where('claseId', isEqualTo: claseId)
        .where('estudianteId', isEqualTo: estudianteId)
        .snapshots();
  }

  // Obtener las sesiones de asistencia creadas para una clase
  Stream<QuerySnapshot> obtenerSesionesDeClase(String claseId) {
    return _firestore
        .collection('sesionesAsistencia')
        .where('claseId', isEqualTo: claseId)
        .snapshots();
  }
}