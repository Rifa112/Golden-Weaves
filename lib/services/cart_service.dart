import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Add to cart
  Future<void> addToCart(Map<String, dynamic> product) async {
    if (uid.isEmpty) return;

    final cartRef = _db
        .collection('carts')
        .doc(uid)
        .collection('items')
        .doc(product['name']);

    final doc = await cartRef.get();

    final int quantityToAdd = product['quantity'] ?? 1;

    // Parse the price properly, removing dollar signs just in case
    dynamic rawPrice = product['price'];
    num parsedPrice = 0;
    if (rawPrice != null) {
      if (rawPrice is String) {
        parsedPrice = num.tryParse(rawPrice.replaceAll('\$', '')) ?? 0;
      } else if (rawPrice is num) {
        parsedPrice = rawPrice;
      }
    }

    if (doc.exists) {
      await cartRef.update({
        'quantity': FieldValue.increment(quantityToAdd),
      });
    } else {
      await cartRef.set({
        'name': product['name'],
        'price': parsedPrice,
        'image': product['image'],
        'size': product['size'],
        'quantity': quantityToAdd,
      });
    }
  }

  // Get cart items
  Stream<QuerySnapshot> getCartItems() {
    return _db
        .collection('carts')
        .doc(uid)
        .collection('items')
        .snapshots();
  }

  // Remove from cart
  Future<void> removeFromCart(String productName) async {
    await _db
        .collection('carts')
        .doc(uid)
        .collection('items')
        .doc(productName)
        .delete();
  }

  // Update quantity
  Future<void> updateQuantity(String productName, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productName);
    } else {
      await _db
          .collection('carts')
          .doc(uid)
          .collection('items')
          .doc(productName)
          .update({'quantity': quantity});
    }
  }

  // Clear cart
  Future<void> clearCart() async {
    final items = await _db
        .collection('carts')
        .doc(uid)
        .collection('items')
        .get();

    for (var doc in items.docs) {
      await doc.reference.delete();
    }
  }
}
