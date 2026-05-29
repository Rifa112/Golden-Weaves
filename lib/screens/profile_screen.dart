import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Stream<DocumentSnapshot>? _profileStream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cache the stream once so it is never re-created on rebuild,
    // ensuring Firestore updates are always delivered to the StreamBuilder.
    _profileStream ??=
        Provider.of<ProfileService>(context, listen: false).getUserData();
  }

  @override
  Widget build(BuildContext context) {
    final profileService = Provider.of<ProfileService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final orderService = Provider.of<OrderService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFF05052B),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: _profileStream,
          builder: (context, snapshot) {
            final currentUser = FirebaseAuth.instance.currentUser;
            String name = currentUser?.displayName ?? 'User';
            String email = currentUser?.email ?? '';
            String phone = '';
            bool dataExists = false;

            if (snapshot.hasData && snapshot.data!.exists) {
              final userData = snapshot.data!.data() as Map<String, dynamic>;
              name = userData['name'] ?? name;
              email = userData['email'] ?? email;
              phone = userData['phone'] ?? '';
              dataExists = true;
            }

            return Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  "MY PROFILE",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                
                // ── Profile Card ──
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A5A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0A0A3C),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email.toUpperCase(),
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              phone,
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white38, size: 20),
                        onPressed: () => _showEditProfileDialog(context, profileService, name, phone),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Recent Orders (Dynamic) ──
                StreamBuilder<QuerySnapshot>(
                  stream: orderService.getOrders(),
                  builder: (context, orderSnapshot) {
                    if (!orderSnapshot.hasData || orderSnapshot.data!.docs.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    var docs = orderSnapshot.data!.docs;
                    docs.sort((a, b) {
                      final aTime = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                      final bTime = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                      if (aTime == null || bTime == null) return 0;
                      return bTime.compareTo(aTime);
                    });

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 16, bottom: 8),
                          child: Text(
                            "Recent Orders",
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                        ),
                        SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: docs.length > 5 ? 5 : docs.length,
                            itemBuilder: (context, index) {
                              final order = docs[index].data() as Map<String, dynamic>;
                              final items = order['items'] as List<dynamic>;
                              if (items.isEmpty) return const SizedBox.shrink();
                              final firstItem = items[0] as Map<String, dynamic>;

                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 65,
                                      height: 65,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: const Color(0xFF6C63FF), width: 2),
                                        image: DecorationImage(
                                          image: AssetImage(firstItem['image'] ?? ''),
                                          fit: BoxFit.cover,
                                          onError: (_, __) {},
                                        ),
                                        color: const Color(0xFF1A1A5A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${order['totalAmount']}',
                                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),

                // ── Size Chart Section ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Size Chart",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          color: Colors.white,
                          child: Image.asset(
                            "assets/img/size_chart.png",
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Menu Buttons ──
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _menu("MY ORDERS", Icons.shopping_bag_outlined, onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const OrdersScreen()),
                        );
                      }),
                      _menu("SAVED ADDRESS", Icons.location_on_outlined),
                      _menu("PAYMENT METHOD", Icons.payment_outlined),
                      const Padding(
                        padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
                        child: Text(
                          "Support",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ),
                      _menu("REWARD POINTS", Icons.star_border),
                      _menu("SETTINGS", Icons.settings_outlined),
                      _menu(
                        "LOG OUT",
                        Icons.logout,
                        textColor: Colors.redAccent,
                        onTap: () async {
                          await authService.logout();
                          if (mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, ProfileService service, String currentName, String currentPhone) {
    final nameController = TextEditingController(text: currentName);
    final phoneController = TextEditingController(text: currentPhone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A5A),
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(color: Colors.white54),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Phone',
                labelStyle: TextStyle(color: Colors.white54),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              final newPhone = phoneController.text.trim();
              if (newName.isEmpty || newPhone.isEmpty) return;

              final error = await service.updateProfile(name: newName, phone: newPhone);
              if (!context.mounted) return;
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
                );
              } else {
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _menu(
    String title,
    IconData icon, {
    Color textColor = Colors.white,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A5A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor.withOpacity(0.7), size: 20),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                letterSpacing: 2,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}
