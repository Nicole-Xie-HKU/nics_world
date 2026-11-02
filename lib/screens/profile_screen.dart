import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

import '../widgets/nics_card.dart';

import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  final authService = AuthService();
  @override
  Widget build(BuildContext context) {

    final user =
        FirebaseAuth.instance.currentUser;

    return Scaffold(

      appBar:
      widget.showAppBar

          ? AppBar(

        title: const Text(
          '❤️ Profile',
        ),

      )

          : null,

      body:
      Padding(

        padding:
        const EdgeInsets.all(20),

        child:
        ListView(

          children: [

            NicsCard(

              child:
              Column(

                children: [

                  CircleAvatar(

                    radius: 40,

                    backgroundColor:
                    Theme.of(context)
                        .colorScheme
                        .primary,

                    child: const Icon(

                      Icons.person,

                      size: 40,

                      color: Colors.white,

                    ),

                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  const Text(

                    'My Account',

                    style: TextStyle(

                      fontSize: 24,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    user?.email ?? '',
                  ),

                ],

              ),

            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(

              width:
              double.infinity,

              child:
              ElevatedButton.icon(

                onPressed: () async {

                  themeNotifier.resetTheme();

                  await authService.logout();

                  if (!mounted) return;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                        (route) => false,
                  );

                },

                icon: const Icon(
                  Icons.logout,
                ),

                label: const Text(
                  'Logout',
                ),

              ),

            ),

            const SizedBox(
              height: 32,
            ),


            const SizedBox(
              height: 24,
            ),

            NicsCard(

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(

                    '🎨 Theme',

                    style: TextStyle(

                      fontSize: 22,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  Column(

                    children: [

                      themeTile(

                        themeId: 'romantic',

                        label: 'Romantic ❤️',

                        color: Colors.pink,

                        onTap: () async {

                          await themeNotifier.setRomantic();

                          setState(() {});

                        },

                      ),

                      themeTile(

                        themeId: 'midnight',

                        label: 'Midnight 💙',

                        color: Colors.blue,

                        onTap: () async {

                          await themeNotifier.setMidnight();

                          setState(() {});

                        },

                      ),

                      themeTile(

                        themeId: 'lavender',

                        label: 'Lavender 💜',

                        color: Colors.purple,

                        onTap: () async {

                          await themeNotifier.setLavender();

                          setState(() {});

                        },

                      ),

                      themeTile(

                        themeId: 'matcha',

                        label: 'Matcha 💚',

                        color: Colors.green,

                        onTap: () async {

                          await themeNotifier.setMatcha();

                          setState(() {});

                        },
                      ),

                      themeTile(

                        themeId: 'fall',

                        label: 'Fall 🧡',

                        color: Colors.orange,

                        onTap: () async {

                          await themeNotifier.setFall();

                          setState(() {});

                        },

                      ),

                    ],

                  ),

                ],

              ),

            ),


            NicsCard(

              child:
              Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(

                    '⚠️ Danger Zone',

                    style: TextStyle(

                      color: Colors.red,

                      fontSize: 22,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  SizedBox(

                    width:
                    double.infinity,

                    child:
                    ElevatedButton(

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        Colors.red,

                        foregroundColor:
                        Colors.white,

                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 16,
                        ),

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                            16,
                          ),
                        ),

                      ),

                      onPressed: () async {

                        final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (context) {

                            return AlertDialog(

                              title: const Text(
                                'Delete Account?',
                              ),

                              content:
                              const Text(
                                'This action cannot be undone.',
                              ),

                              actions: [

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      false,
                                    );
                                  },
                                  child: const Text(
                                    'Cancel',
                                  ),
                                ),

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      true,
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                  ),
                                ),

                              ],

                            );
                          },
                        );

                        if (confirmed != true) {
                          return;
                        }

                        try {

                          await authService
                              .deleteAccount();

                          if (!mounted) return;

                          Navigator.of(context)
                              .pushNamedAndRemoveUntil(
                            '/login',
                                (route) => false,
                          );

                        } catch (e) {

                          ScaffoldMessenger.of(
                              context)
                              .showSnackBar(

                            SnackBar(
                              content:
                              Text(e.toString()),
                            ),

                          );

                        }

                      },

                      child: const Text(
                        'Delete Account',
                      ),

                    ),

                  ),

                ],

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget themeTile({
    required String themeId,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {

    final selected =
        themeNotifier.currentTheme ==
            themeId;

    return Card(

      child: ListTile(

        leading: CircleAvatar(
          backgroundColor: color,
        ),

        title: Text(label),

        trailing: selected
            ? const Icon(
          Icons.check_circle,
          color: Colors.green,
        )
            : const Icon(
          Icons.circle_outlined,
        ),

        onTap: onTap,

      ),

    );

  }
}