import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================================================
  // VERIFICAR SI LA MATRÍCULA YA EXISTE
  // =========================================================
  Future<bool> matriculaExiste(String matricula) async {
    final query = await _db
        .collection('estudiantes')
        .where('matricula', isEqualTo: matricula)
        .get();
    return query.docs.isNotEmpty;
  }
  // =========================================================
  // VERIFICAR SI EL CORREO EXISTE EN FIRESTORE
  // =========================================================
  Future<bool> correoRegistrado(String email) async {
    // Buscar en estudiantes
    final studentQuery = await _db
        .collection('estudiantes')
        .where('email', isEqualTo: email.trim())
        .get();
    if (studentQuery.docs.isNotEmpty) return true;

    // Buscar en maestros
    final teacherQuery = await _db
        .collection('maestros')
        .where('email', isEqualTo: email.trim())
        .get();
    return teacherQuery.docs.isNotEmpty;
  }

  // =========================================================
  // REGISTRO DE ESTUDIANTE CON VALIDACIONES
  // =========================================================
  Future<User?> registerEstudiante({
    required String email,
    required String password,
    required String nombre,
    required String apellidoP,
    required String apellidoM,
    required String matricula,
    required String carrera,
  }) async {
    try {
      // Validar matrícula antes de crear la cuenta
      bool existeMat = await matriculaExiste(matricula);
      if (existeMat) {
        throw 'La matrícula ya está registrada por otro alumno.';
      }

      // Crear usuario en Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      User? user = result.user;

      // Guardar en Firestore
      if (user != null) {
        await _db.collection('estudiantes').doc(user.uid).set({
          'uid': user.uid,
          'nombre': nombre,
          'apellidoPaterno': apellidoP,
          'apellidoMaterno': apellidoM,
          'matricula': matricula,
          'carrera': carrera,
          'email': email.trim(),
          'rol': 'estudiante',
          'fechaRegistro': DateTime.now(),
        });
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e.code);
    } catch (e) {
      throw e.toString();
    }
  }

  // =========================================================
  // INICIO DE SESIÓN CON VALIDACIÓN DE ROL
  // =========================================================
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        String rol = "";
        
        // Buscar en estudiantes
        DocumentSnapshot studentDoc = await _db.collection('estudiantes').doc(user.uid).get();
        if (studentDoc.exists) {
          rol = "estudiante";
        } else {
          // Buscar en maestros
          DocumentSnapshot teacherDoc = await _db.collection('maestros').doc(user.uid).get();
          if (teacherDoc.exists) {
            rol = "maestro";
          }
        }

        if (rol.isNotEmpty) {
          return {'user': user, 'rol': rol};
        } else {
          await _auth.signOut();
          throw 'No se encontró perfil de usuario en la base de datos.';
        }
      }
      throw 'Error: Usuario no válido.';
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e.code);
    } catch (e) {
      throw e.toString();
    }
  }

  // =========================================================
  // RECUPERACIÓN DE CONTRASEÑA
  // =========================================================
  Future<void> resetPassword(String email) async {
    try {
      if (email.isEmpty) throw 'Ingresa un correo para continuar.';

      bool existe = await correoRegistrado(email);
      if (!existe) {
        throw 'Este correo no está registrado en el sistema.';
      }

      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e.code);
    } catch (e) {
      throw e.toString();
    }
  }
  // =========================================================
  // MÉTODOS AUXILIARES
  // =========================================================
  Future<void> signOut() async => await _auth.signOut();

  User? getCurrentUser() => _auth.currentUser;

  String _handleAuthError(String code) {
    switch (code) {
      case 'email-already-in-use': return 'Este correo ya está registrado.';
      case 'weak-password': return 'La contraseña es muy débil (mín. 6 caracteres).';
      case 'invalid-email': return 'El formato del correo no es válido.';
      case 'user-not-found': return 'No existe una cuenta con este correo.';
      case 'wrong-password': return 'La contraseña es incorrecta.';
      case 'network-request-failed': return 'Error de conexión. Revisa tu internet.';
      case 'too-many-requests': return 'Demasiados intentos. Inténtalo más tarde.';
      default: return 'Error de autenticación: $code';
    }
  }
}