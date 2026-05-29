import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final String brand;
  final int price;
  int qty;
  final String image;

  CartItem({
    required this.name,
    required this.brand,
    required this.price,
    required this.qty,
    required this.image,
  });
}

class CartManager extends ChangeNotifier {
  // Singleton pattern
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal();

  final List<CartItem> _items = [
    CartItem(
      name: "LUXURIOUS MAROON",
      brand: "Golden Weaves",
      price: 65,
      qty: 1,
      image: "assets/img/Luxurious maroon.png",
    ),
  ];

  List<CartItem> get items => _items;

  void addToCart(Map<String, String> product, int quantity) {
    // Parse price string like "$45"
    int price = int.tryParse(product["price"]!.replaceAll('\$', '')) ?? 0;

    // Check if item already exists
    int index = _items.indexWhere((item) => item.name == product["name"]);

    if (index != -1) {
      _items[index].qty += quantity;
    } else {
      _items.add(
        CartItem(
          name: product["name"]!,
          brand: "Golden Weaves",
          price: price,
          qty: quantity,
          image: product["image"]!,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(int index, int delta) {
    _items[index].qty += delta;
    if (_items[index].qty <= 0) {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  int get subTotal =>
      _items.fold(0, (sum, item) => sum + (item.price * item.qty));
  int get shipping => 110;
  int get discount => 40;
  int get total => subTotal + shipping - discount;
}
