import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'coupon_list_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen
    extends StatefulWidget {

  const MainNavigationScreen({
    super.key,
  });

  @override
  State<MainNavigationScreen>
  createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<
        MainNavigationScreen> {

  int selectedIndex = 0;

  final pages = [

    const HomeScreen(
      showAppBar: false,
    ),

    const CouponListScreen(
      showAppBar: false,
    ),

    const NotificationScreen(
      showAppBar: false,
    ),

    const ProfileScreen(
      showAppBar: false,
    ),

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: pages[selectedIndex],

      bottomNavigationBar:
      NavigationBar(

        selectedIndex:
        selectedIndex,

        onDestinationSelected:
            (index) {

          setState(() {

            selectedIndex =
                index;

          });

        },

        destinations: const [

          NavigationDestination(
            icon: Icon(
              Icons.home,
            ),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.card_giftcard,
            ),
            label: 'Coupons',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.notifications,
            ),
            label: 'Notifications',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.person,
            ),
            label: 'Profile',
          ),

        ],

      ),

    );
  }
}