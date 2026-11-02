import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'coupon_list_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen
    extends StatefulWidget {

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  State<MainNavigationScreen>
  createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<
        MainNavigationScreen> {

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  final pages = [

    const HomeScreen(
      showAppBar: false,
    ),

    const CouponListScreen(
      showAppBar: true,
    ),

    const NotificationScreen(
      showAppBar: true,
    ),

    const ProfileScreen(
      showAppBar: false,
    ),

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      floatingActionButton: PopupMenuButton<String>(
        offset: const Offset(0, -160),
        position: PopupMenuPosition.over,
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primary,
            borderRadius:
            BorderRadius.circular(28),
          ),
          child: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),

        onSelected: (value) {

          if (value == 'createCoupon') {

            Navigator.pushNamed(
              context,
              '/createCoupon',
            );

          }

          if (value == 'viewCoupons') {

            setState(() {

              selectedIndex = 1;

            });

          }

          if (value == 'profile') {

            setState(() {

              selectedIndex = 3;

            });

          }

        },

        itemBuilder: (context) => [

          PopupMenuItem(
            value: 'createCoupon',
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(16),
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.12),
              ),
              child: const Row(
                children: [

                  Icon(
                    Icons.add_circle,
                  ),

                  SizedBox(width: 12),

                  Text(
                    'Create Coupon',
                  ),

                ],
              ),
            ),
          ),

          PopupMenuItem(
            value: 'viewCoupons',
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(16),
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.12),
              ),
              child: const Row(
                children: [

                  Icon(
                    Icons.card_giftcard,
                  ),

                  SizedBox(width: 12),

                  Text(
                    'View Coupons',
                  ),

                ],
              ),
            ),
          ),

          PopupMenuItem(
            value: 'profile',
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.circular(16),
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.12),
              ),
              child: const Row(
                children: [

                  Icon(
                    Icons.person,
                  ),

                  SizedBox(width: 12),

                  Text(
                    'Profile',
                  ),

                ],
              ),
            ),
          ),

        ],

      ),

      bottomNavigationBar:
      NavigationBar(

        indicatorColor:
        Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: 0.18),

        selectedIndex:
        selectedIndex,

        onDestinationSelected:
            (index) {

          setState(() {

            selectedIndex =
                index;

          });

        },

        destinations: [

          NavigationDestination(

            icon: const Icon(
              Icons.home_outlined,
            ),

            selectedIcon: Icon(

              Icons.home,

              color:
              Theme.of(context)
                  .colorScheme
                  .primary,

            ),

            label: 'Home',

          ),

          NavigationDestination(

            icon: const Icon(
              Icons.card_giftcard_outlined,
            ),

            selectedIcon: Icon(

              Icons.card_giftcard,

              color:
              Theme.of(context)
                  .colorScheme
                  .primary,

            ),

            label: 'Coupons',

          ),

          NavigationDestination(

            icon: const Icon(
              Icons.notifications_outlined,
            ),

            selectedIcon: Icon(

              Icons.notifications,

              color:
              Theme.of(context)
                  .colorScheme
                  .primary,

            ),

            label: 'Notifications',

          ),

          NavigationDestination(

            icon: const Icon(
              Icons.person_outline,
            ),

            selectedIcon: Icon(

              Icons.person,

              color:
              Theme.of(context)
                  .colorScheme
                  .primary,

            ),

            label: 'Profile',

          ),

        ],

      ),

    );
  }
}