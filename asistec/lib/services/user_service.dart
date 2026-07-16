import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return null;

      DocumentSnapshot studentDoc = await _db.collection('estudiantes').doc(user.uid).get();
      if (studentDoc.exists) return studentDoc.data() as Map<String, dynamic>;

      DocumentSnapshot teacherDoc = await _db.collection('maestros').doc(user.uid).get();
      if (teacherDoc.exists) return teacherDoc.data() as Map<String, dynamic>;

      return null;
    } catch (e) {
      return null;
    }
  }
}