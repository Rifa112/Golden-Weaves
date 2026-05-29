import 'package:flutter/material.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onSearchTap;
  const HomeScreen({super.key, this.onSearchTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> _filteredProducts = [];
  String _selectedCategory = "ALL";

  final List<String> categories = [
    "ALL",
    "FESTIVE",
    "BRIDAL",
    "WEDDING",
    "PARTY",
    "OFFICE",
  ];

  final List<Map<String, String>> products = [
    {
      "name": "ELEGANT NAVY",
      "price": "\$45",
      "image": "assets/img/Elegant navy.png",
      "category": "FESTIVE",
    },
    {
      "name": "OPULENT GOLD",
      "price": "\$45",
      "image": "assets/img/Opulent gold.png",
      "category": "FESTIVE",
    },
    {
      "name": "GOLDEN ELEGANCE",
      "price": "\$45",
      "image": "assets/img/Golden elegance.png",
      "category": "BRIDAL",
    },
    {
      "name": "ELEGANT BLACK",
      "price": "\$45",
      "image": "assets/img/Elegant black.png",
      "category": "BRIDAL",
    },
    {
      "name": "ELEGANT WHITE",
      "price": "\$45",
      "image": "assets/img/Elegant white.png",
      "category": "WEDDING",
    },
    {
      "name": "OPULENT NAVY",
      "price": "\$45",
      "image": "assets/img/Opulent navy.png",
      "category": "WEDDING",
    },
    {
      "name": "ELEGANT EMERALD",
      "price": "\$45",
      "image": "assets/img/Elegant emerald.png",
      "category": "PARTY",
    },
    {
      "name": "WHITE AND GOLD",
      "price": "\$45",
      "image": "assets/img/white and gold.png",
      "category": "PARTY",
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredProducts = products;
  }

  void _filterByCategory() {
    setState(() {
      _filteredProducts = products.where((product) {
        return _selectedCategory == "ALL" ||
            product["category"] == _selectedCategory;
      }).toList();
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

                  // Search box — tapping redirects to Browse screen
                  GestureDetector(
                    onTap: widget.onSearchTap,
                    child: Container(
                      height: 35,
                      width: 140,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C6C),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Colors.white54, size: 16),
                          SizedBox(width: 6),
                          Text(
                            "Search",
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Category Navigation Bar ──
            Container(
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF3F3D9C)],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    bool isSelected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategory = cat);
                        _filterByCategory();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // ── Title ──
            const Text(
              "COLLECTION OF GOLDEN WEAVES",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                height: 1.2,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 12),

            // ── Product Grid ──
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
                          border: Border.all(
                            color: Colors.transparent,
                            width: 2,
                          ),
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
