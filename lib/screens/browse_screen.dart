import 'package:flutter/material.dart';
import 'product_detail_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> _filteredProducts = [];

  final List<Map<String, String>> products = [
    {
      "name": "ELEGANT NAVY",
      "price": "\$45",
      "image": "assets/img/Elegant navy.png",
    },
    {
      "name": "OPULENT GOLD",
      "price": "\$45",
      "image": "assets/img/Opulent gold.png",
    },
    {
      "name": "GOLDEN ELEGANCE",
      "price": "\$45",
      "image": "assets/img/Golden elegance.png",
    },
    {
      "name": "ELEGANT BLACK",
      "price": "\$45",
      "image": "assets/img/Elegant black.png",
    },
    {
      "name": "ELEGANT WHITE",
      "price": "\$45",
      "image": "assets/img/Elegant white.png",
    },
    {
      "name": "OPULENT NAVY",
      "price": "\$45",
      "image": "assets/img/Opulent navy.png",
    },
    {
      "name": "ELEGANT EMERALD",
      "price": "\$45",
      "image": "assets/img/Elegant emerald.png",
    },
    {
      "name": "WHITE AND GOLD",
      "price": "\$45",
      "image": "assets/img/white and gold.png",
    },
    {
      "name": "LUXURIOUS MAROON",
      "price": "\$45",
      "image": "assets/img/Luxurious maroon.png",
    },
    {
      "name": "ELEGANT PURPLE",
      "price": "\$45",
      "image": "assets/img/Elegant purple.png",
    },
    {
      "name": "ELEGANT DETAIL",
      "price": "\$45",
      "image": "assets/img/Elegant detailing.png",
    },
    {
      "name": "ELEGANT BRIDAL",
      "price": "\$45",
      "image": "assets/img/Elegant bridal.png",
    },
    {
      "name": "ELEGANT PINK",
      "price": "\$45",
      "image": "assets/img/Elegant pink.png",
    },
    {
      "name": "GOLD EMBROIDERY",
      "price": "\$45",
      "image": "assets/img/gold embroidery.png",
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredProducts = products;
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProducts = products
          .where(
            (product) =>
                product["name"]!.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05052B),

      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Golden Weaves",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  // Search pill
                  Container(
                    height: 35,
                    width: 140,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C6C),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _filterProducts,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Search",
                          hintStyle: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                          icon: Icon(
                            Icons.search,
                            color: Colors.white54,
                            size: 16,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Product Grid (FULL SCREEN) ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: GridView.builder(
                  itemCount: _filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.65,
                  ),
                  itemBuilder: (context, index) {
                    final item = _filteredProducts[index];

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProductDetailScreen(product: item),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A3C),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          children: [
                            // Image
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Image.asset(
                                    item["image"]!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Name
                            Text(
                              item["name"]!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 2),

                            // Price
                            Text(
                              item["price"]!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),

                            const SizedBox(height: 6),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
