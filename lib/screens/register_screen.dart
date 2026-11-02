import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

import '../widgets/nics_card.dart';
import '../widgets/nics_input.dart';
import '../theme/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  final authService = AuthService();
  final firestoreService = FirestoreService();

  Future<void> register() async {
    try {
      print("REGISTER START");

      final credential = await authService.register(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      print("AUTH SUCCESS");
      print(credential.user?.uid);

      await firestoreService.createUser(
        uid: credential.user!.uid,
        email: emailController.text.trim(),
        displayName: nameController.text.trim(),
      );

      print("FIRESTORE SUCCESS");

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      print("REGISTER ERROR");
      print(e);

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

        child:
        Center(

          child:
          SingleChildScrollView(

            padding:
            const EdgeInsets.all(24),

            child:
            NicsCard(

              child:
              Column(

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
                    'Join Nics World',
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
                    'Create your account',
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  TextField(
                    controller:
                    nameController,
                    decoration:
                    nicsInput(
                      'Name',
                    ),
                  ),

                  const SizedBox(
                    height: 16,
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

                    child:
                    ElevatedButton(

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        AppColors.blushPink,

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

                      onPressed:
                      register,

                      child: const Text(
                        'Create Account',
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
                        '/login',
                      );

                    },

                    child: const Text(
                      'Already have an account? Login',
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