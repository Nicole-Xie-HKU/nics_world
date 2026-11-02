import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/couple_link_screen.dart';
import 'screens/create_coupon_screen.dart';
import 'screens/coupon_list_screen.dart';
import 'screens/manage_couple_screen.dart';
import 'screens/manage_tags_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'services/push_notification_service.dart';

import 'theme/app_theme.dart';
import 'theme/theme_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await PushNotificationService()
      .initialize();

  final user =
      FirebaseAuth.instance.currentUser;

  if (user != null) {

    await themeNotifier.loadTheme(
      user.uid,
    );

  }

  print(
    'Current user: ${FirebaseAuth.instance.currentUser?.uid}',
  );

  runApp(const MyApp());
}

final themeNotifier =
ThemeNotifier();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return AnimatedBuilder(

      animation: themeNotifier,

      builder: (context, _) {

        return MaterialApp(

          theme: themeNotifier.theme,

          debugShowCheckedModeBanner: false,

          home: FirebaseAuth.instance.currentUser == null

              ? const LoginScreen()

              : const MainNavigationScreen(),

          routes: {

            '/register': (_) =>
            const RegisterScreen(),

            '/login': (_) =>
            const LoginScreen(),

            '/home': (_) =>
            const MainNavigationScreen(),

            '/couple': (_) =>
            const CoupleLinkScreen(),

            '/createCoupon': (_) =>
            const CreateCouponScreen(),

            '/coupons': (_) =>
                CouponListScreen(),

            '/manageCouple': (_) =>
            const ManageCoupleScreen(),

            '/manageTags': (_) =>
            const ManageTagsScreen(),

            '/profile': (_) =>
            const ProfileScreen(),

          },

        );

      },

    );

  }
}