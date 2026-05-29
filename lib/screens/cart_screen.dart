import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cart_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final int _shipping = 110;
  final int _discount = 40;

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: const Color(0xFF05052B),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header — always visible, outside StreamBuilder ──
            const SizedBox(height: 10),
            Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  "MY CART",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (canPop)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Content ──
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: cartService.getCartItems(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, color: Colors.white24, size: 80),
                          SizedBox(height: 16),
                          Text(
                            "Your cart is empty",
                            style: TextStyle(color: Colors.white54, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }

                  // ── Calculate totals ──
                  int subTotal = 0;
                  for (var doc in docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final int price = (data['price'] ?? 0).toInt();
                    final int qty = (data['quantity'] ?? 1).toInt();
                    subTotal += price * qty;
                  }
                  final int total = subTotal + _shipping - _discount;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        // ── Cart Items ──
                        ...docs.map((doc) {
                          final item = doc.data() as Map<String, dynamic>;
                          final String name = item['name'] ?? 'Unknown';
                          final int qty = (item['quantity'] ?? 1).toInt();
                          final double price = (item['price'] ?? 0).toDouble();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A3C),
                              border: Border.all(color: const Color(0xFF3B3B98)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                // ── Product Image ──
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    item['image'] ?? '',
                                    width: 65,
                                    height: 65,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 65,
                                      height: 65,
                                      color: const Color(0xFF1A1A5A),
                                      child: const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: Colors.white24,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                // ── Product Info ──
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Golden Weaves",
                                        style: TextStyle(
                                          color: Color(0xFF6C63FF),
                                          fontSize: 10,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          letterSpacing: 1,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Size: ${item['size'] ?? 'N/A'}',
                                        style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // ── Qty + Price + Delete ──
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => cartService.updateQuantity(name, qty - 1),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF020220),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              "-",
                                              style: TextStyle(color: Colors.white, fontSize: 16),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          child: Text(
                                            "$qty",
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => cartService.updateQuantity(name, qty + 1),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF020220),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              "+",
                                              style: TextStyle(color: Colors.white, fontSize: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "\$${(price * qty).toStringAsFixed(0)}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  onPressed: () => cartService.removeFromCart(name),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 10),

                        // ── Order Summary ──
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0A3C),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Order Summary",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _row("SUB TOTAL", "\$ $subTotal"),
                              _row("SHIPPING", "\$ $_shipping"),
                              _row("DISCOUNT", "\$ $_discount"),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Divider(color: Colors.white24),
                              ),
                              _row("TOTAL", "\$ $total", bold: true),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Proceed to Pay ──
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CheckoutScreen(
                                    cartItems: docs
                                        .map((d) => d.data() as Map<String, dynamic>)
                                        .toList(),
                                    subTotal: subTotal,
                                    total: total,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "PROCEED TO PAY",
                              style: TextStyle(
                                color: Colors.white,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? Colors.white : Colors.white70,
              fontSize: bold ? 15 : 12,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: bold ? const Color(0xFF6C63FF) : Colors.white,
              fontSize: bold ? 17 : 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
