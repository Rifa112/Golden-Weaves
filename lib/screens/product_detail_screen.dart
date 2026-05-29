import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, String> product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int selectedSizeIndex = 2;
  int quantity = 1;
  int currentImage = 0;

  final List<String> sizes = ["XS", "S", "M", "L", "XL", "XXL"];

  @override
  Widget build(BuildContext context) {
    final List<String> images = [
      widget.product["image"]!,
      "assets/img/11.png",
      "assets/img/2.png",
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF05052B),
      body: Column(
        children: [
          Stack(
            children: [
              SizedBox(
                height: 380,
                width: double.infinity,
                child: PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => currentImage = i),
                  itemBuilder: (_, i) {
                    return Image.asset(images[i], fit: BoxFit.cover);
                  },
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: currentImage == i ? 10 : 6,
                      height: currentImage == i ? 10 : 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(currentImage == i ? 1.0 : 0.4),
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xFF020220)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Golden Weaves",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            widget.product["name"]!,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => const Icon(
                                  Icons.star,
                                  color: Colors.blue,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                "5.0 (3,040 reviews)",
                                style: TextStyle(color: Colors.white54, fontSize: 11),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.product["price"]!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Selected Size",
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(sizes.length, (i) {
                              final selected = selectedSizeIndex == i;
                              return GestureDetector(
                                onTap: () => setState(() => selectedSizeIndex = i),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF9C6B3D)
                                        : const Color(0xFF1A1A5A),
                                  ),
                                  child: Text(
                                    sizes[i],
                                    style: TextStyle(
                                      color: selected ? Colors.white : Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "Crafted with premium fabric, this dress offers a perfect blend of comfort and sophistication. Elevate your look with timeless elegance.",
                            style: TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Text(
                                "Quantity  ",
                                style: TextStyle(color: Colors.white54),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (quantity > 1) setState(() => quantity--);
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    "-",
                                    style: TextStyle(color: Colors.white, fontSize: 20),
                                  ),
                                ),
                              ),
                              Text(
                                "$quantity",
                                style: const TextStyle(color: Colors.white),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => quantity++),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    "+",
                                    style: TextStyle(color: Colors.white, fontSize: 20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _handleAddToCart(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "ADD TO CART",
                          style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 2,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleAddToCart(BuildContext context) async {
    final cartService = Provider.of<CartService>(context, listen: false);

    // Extract numerical price from string like "$ 1,200"
    String priceStr = widget.product['price'] ?? "0";
    double price = double.tryParse(priceStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    final productData = {
      'name': widget.product['name'],
      'price': price,
      'image': widget.product['image'],
      'size': sizes[selectedSizeIndex],
      'quantity': quantity,
    };

    await cartService.addToCart(productData);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${widget.product['name']} added to cart!"),
          backgroundColor: const Color(0xFF6C63FF),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: "VIEW CART",
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
        ),
      );
    }
  }
}
