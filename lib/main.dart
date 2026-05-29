import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golden_weaves/screens/login_screen.dart';
import 'package:golden_weaves/screens/main_screen.dart';
import 'package:golden_weaves/services/auth_service.dart';
import 'package:golden_weaves/services/cart_service.dart';
import 'package:golden_weaves/services/order_service.dart';
import 'package:golden_weaves/services/profile_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GoldenWeavesApp());
}

class GoldenWeavesApp extends StatelessWidget {
  const GoldenWeavesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<CartService>(create: (_) => CartService()),
        Provider<OrderService>(create: (_) => OrderService()),
        Provider<ProfileService>(create: (_) => ProfileService()),
      ],
      child: MaterialApp(
        title: 'Golden Weaves',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF05052B)),
          useMaterial3: true,
        ),
        home: FirebaseAuth.instance.currentUser != null
            ? const MainScreen()
            : const LoginScreen(),
      ),
    );
  }
}
