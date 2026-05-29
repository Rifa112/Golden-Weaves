import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  Stream<DocumentSnapshot> getUserData() {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<String?> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      await _db.collection('users').doc(uid).set({
        'name': name,
        'phone': phone,
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
