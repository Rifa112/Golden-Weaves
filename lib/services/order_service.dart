import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Place order
  Future<String?> placeOrder({
    required List<Map<String, dynamic>> items,
    required String fullName,
    required String address,
    required String city,
    required String zip,
    required String phone,
    required String paymentMethod,
    required int totalAmount,
  }) async {
    try {
      await _db.collection('orders').add({
        'userId': uid,
        'items': items,
        'deliveryDetails': {
          'fullName': fullName,
          'address': address,
          'city': city,
          'zip': zip,
          'phone': phone,
        },
        'paymentMethod': paymentMethod,
        'totalAmount': totalAmount,
        'status': 'pending',
        'createdAt': DateTime.now(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Get orders
  Stream<QuerySnapshot> getOrders() {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }
}
