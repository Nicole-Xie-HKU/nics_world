import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/couple_link_screen.dart';
import 'screens/create_coupon_screen.dart';
import 'screens/coupon_list_screen.dart';
import 'screens/edit_coupon_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/register',

      routes: {
        '/register': (_) => const RegisterScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => HomeScreen(),
        '/couple': (_) => const CoupleLinkScreen(),
        '/createCoupon': (_) => const CreateCouponScreen(),
        '/coupons': (_) => CouponListScreen(),
      },
    );
  }
}