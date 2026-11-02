import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

import '../widgets/nics_card.dart';
import '../widgets/nics_input.dart';
import '../theme/app_colors.dart';

import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final authService = AuthService();

  Future<void> login() async {
    try {
      await authService.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      await themeNotifier.loadTheme(
        FirebaseAuth.instance.currentUser!.uid,
      );

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor:
      AppColors.cream,

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding:
            const EdgeInsets.all(24),

            child: NicsCard(

              child: Column(

                mainAxisSize:
                MainAxisSize.min,

                children: [

                  const Text(
                    '❤️',
                    style: TextStyle(
                      fontSize: 50,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  const Text(
                    'Nics World',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Welcome Back',
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  TextField(
                    controller:
                    emailController,
                    decoration:
                    nicsInput(
                      'Email',
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  TextField(
                    controller:
                    passwordController,
                    obscureText: true,
                    decoration:
                    nicsInput(
                      'Password',
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  SizedBox(

                    width:
                    double.infinity,

                    child: ElevatedButton(

                      style:
                      ElevatedButton
                          .styleFrom(

                        backgroundColor:
                        AppColors.blushPink,

                        foregroundColor:
                        Colors.white,

                        padding:
                        const EdgeInsets
                            .symmetric(
                          vertical: 16,
                        ),

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            16,
                          ),
                        ),

                      ),

                      onPressed: login,

                      child: const Text(
                        'Login',
                      ),

                    ),

                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  TextButton(

                    onPressed: () {

                      Navigator.pushNamed(
                        context,
                        '/register',
                      );

                    },

                    child: const Text(
                      "Don't have an account? Create one 💕",
                    ),

                  ),

                ],

              ),

            ),

          ),

        ),

      ),

    );
  }
}