import 'package:cloud_firestore/cloud_firestore.dart';

class ClasesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> crearClase({
    required String nombre,
    required String grupo,
    required String horario,
    required String maestroId,
  }) async {
    DocumentReference docRef = _firestore.collection("clases").doc();
    await docRef.set({
      "id": docRef.id,
      "nombre": nombre,
      "grupo": grupo,
      "horario": horario,
      "maestroId": maestroId,
    });
  }
  // =========================================================
  // ELIMINAR CLASE
  // =========================================================
  Future<void> eliminarClase(String claseId) async {
    await _firestore.collection("clases").doc(claseId).delete();
  }
  // =========================================================
  // STREAM DE CLASES DEL MAESTRO
  // =========================================================
  Stream<QuerySnapshot> obtenerClasesMaestroStream(String maestroId) {
    return _firestore
        .collection("clases")
        .where("maestroId", isEqualTo: maestroId)
        .snapshots();
  }
  // =========================================================
  // OBTENER IDS DE LAS CLASES DEL ALUMNO
  // =========================================================
  Future<List<String>> obtenerIdsClasesAlumno(String uidAlumno) async {
    try {
      QuerySnapshot inscripciones = await _firestore
          .collection("estudiantes")
          .doc(uidAlumno)
          .collection("inscripciones")
          .get();

      List<String> ids = inscripciones.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['claseId'] as String)
          .toList();

      return ids;
    } catch (e) {
      print("Error al obtener inscripciones de alumno: $e");
      return [];
    }
  }

  // =========================================================
  // STREAM DE CLASES DEL ALUMNO POR LISTA DE IDS
  // =========================================================
  Stream<QuerySnapshot> obtenerClasesPorIdsStream(List<String> clasesIds) {
    if (clasesIds.isEmpty) return const Stream.empty();
    
    return _firestore
        .collection("clases")
        .where(FieldPath.documentId, whereIn: clasesIds)
        .snapshots();
  }
  // =========================================================
  // OBTENER NOMBRE DEL MAESTRO
  // =========================================================
  Future<String> obtenerNombreUsuario(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('maestros').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        String nombre = data['nombre'] ?? '';
        String apellidoP = data['apellidoPaterno'] ?? '';
        String apellidoM = data['apellidoMaterno'] ?? '';
        
        String nombreCompleto = "$nombre $apellidoP $apellidoM".trim();
        return nombreCompleto.isEmpty ? 'Usuario sin nombre' : nombreCompleto;
      }
      return 'Usuario desconocido';
    } catch (e) {
      return 'Error al obtener nombre';
    }
  }

  // =========================================================
  // GESTIÓN DE INSCRIPCIONES 
  // =========================================================
  Stream<QuerySnapshot> obtenerInscripcionesDeClase(String claseId) {
    return _firestore
        .collectionGroup('inscripciones')
        .where('claseId', isEqualTo: claseId)
        .orderBy('fechaCreacion', descending: true)
        .snapshots();
  }

  Future<String> obtenerNombreEstudiante(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('estudiantes').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        String nombre = data['nombre'] ?? '';
        String apellidoP = data['apellidoPaterno'] ?? '';
        String apellidoM = data['apellidoMaterno'] ?? '';
        
        String nombreCompleto = "$nombre $apellidoP $apellidoM".trim();
        return nombreCompleto.isEmpty ? 'Estudiante sin nombre' : nombreCompleto;
      }
      return 'Estudiante desconocido';
    } catch (e) {
      return 'Error al obtener nombre';
    }
  }
  // =========================================================
  // INSCRIBIR ESTUDIANTE POR CORREO
  // =========================================================
  Future<String> inscribirEstudiantePorCorreo(String correo, String claseId) async {
    try {
      QuerySnapshot userQuery = await _firestore
          .collection('estudiantes')
          .where('correo', isEqualTo: correo)
          .limit(1)
          .get();
          
      if (userQuery.docs.isEmpty) {
        userQuery = await _firestore.collection('estudiantes').where('email', isEqualTo: correo).limit(1).get();
      }

      if (userQuery.docs.isEmpty) {
        return "No se encontró ningún alumno con ese correo electrónico.";
      }

      String estudianteId = userQuery.docs.first.id;

      QuerySnapshot verificacion = await _firestore
          .collection('estudiantes')
          .doc(estudianteId)
          .collection('inscripciones')
          .where('claseId', isEqualTo: claseId)
          .get();

      if (verificacion.docs.isNotEmpty) {
        return "El alumno ya se encuentra inscrito en esta clase.";
      }

      DocumentReference inscripcionRef = _firestore
          .collection('estudiantes')
          .doc(estudianteId)
          .collection('inscripciones')
          .doc();

      await inscripcionRef.set({
        "id": inscripcionRef.id,
        "claseId": claseId,
        "estudianteId": estudianteId,
        "fechaCreacion": FieldValue.serverTimestamp(),
      });

      return "Alumno inscrito correctamente.";
    } catch (e) {
      return "Error al inscribir: $e";
    }
  }
  // =========================================================
  // ELIMINAR ESTUDIANTE DE LA CLASE
  // =========================================================
  Future<void> eliminarInscripcion(String estudianteId, String inscripcionId) async {
    await _firestore
        .collection('estudiantes')
        .doc(estudianteId)
        .collection('inscripciones')
        .doc(inscripcionId)
        .delete();
  }
}