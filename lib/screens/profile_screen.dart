import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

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
          'Profile',
        ),
      )
          : null,

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [

            Text(
              'Account',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 8),

            Text(
              user?.email ?? '',
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () async {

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

            const SizedBox(height: 32),

            Text(
              '⚠️ Danger Zone ⚠️',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                Colors.red,
                foregroundColor:
                Colors.white,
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
                        'This will permanently delete:\n\n'
                            '• Your account\n'
                            '• Your coupons\n'
                            '• Your Firestore profile\n\n'
                            'You will be removed from your couple.\n\n'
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

                  await authService.deleteAccount();

                  if (!mounted) return;

                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text(
                          'Success',
                        ),
                        content:
                        const Text(
                          'Your account has been deleted.',
                        ),
                        actions: [

                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                  context);
                            },
                            child:
                            const Text(
                              'OK',
                            ),
                          ),

                        ],
                      );
                    },
                  );

                  if (!mounted) return;

                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(
                    '/login',
                        (route) => false,
                  );

                } catch (e) {

                  if (!mounted) return;

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString(),
                      ),
                    ),
                  );

                }

              },
              child: const Text(
                'Delete Account',
              ),
            ),

          ],
        ),
      ),
    );
  }
}