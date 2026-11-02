import 'package:flutter/material.dart';
import '../services/couple_service.dart';
import 'package:flutter/services.dart';

import '../widgets/nics_card.dart';
import '../widgets/nics_input.dart';

class CoupleLinkScreen extends StatefulWidget {
  const CoupleLinkScreen({super.key});

  @override
  State<CoupleLinkScreen> createState() => _CoupleLinkScreenState();
}

class _CoupleLinkScreenState extends State<CoupleLinkScreen> {
  final codeController = TextEditingController();

  final coupleService = CoupleService();

  String generatedCode = '';

  Future<void> createInvite() async {
    final code = await coupleService.createCouple();

    setState(() {
      generatedCode = code;
    });
  }

  Future<void> joinInvite() async {
    try {
      await coupleService.joinCouple(
        codeController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Partner linked successfully ❤️'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          '❤️ Link Partner',
        ),

      ),

      body:
      SingleChildScrollView(

        padding:
        const EdgeInsets.all(24),

        child:
        NicsCard(

          child:
          Column(

            crossAxisAlignment:
            CrossAxisAlignment.stretch,

            children: [

              const Text(

                '💕 Connect With Your Partner',

                textAlign:
                TextAlign.center,

                style: TextStyle(

                  fontSize: 24,

                  fontWeight:
                  FontWeight.bold,

                ),

              ),

              const SizedBox(
                height: 24,
              ),

              ElevatedButton(

                onPressed:
                createInvite,

                child: const Text(
                  'Generate Invite Code',
                ),

              ),

              const SizedBox(
                height: 24,
              ),

              if (generatedCode.isNotEmpty)

                Container(

                  padding:
                  const EdgeInsets.all(
                    20,
                  ),

                  decoration:
                  BoxDecoration(

                    color:
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),

                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),

                  ),

                  child:
                  Column(

                    children: [

                      const Text(

                        'Your Invite Code',

                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),

                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(

                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [

                          Flexible(

                            child:
                            SelectableText(

                              generatedCode,

                              style:
                              TextStyle(

                                fontSize: 32,

                                color:
                                Theme.of(context)
                                    .colorScheme
                                    .primary,

                                fontWeight:
                                FontWeight.bold,

                              ),

                            ),

                          ),

                          IconButton(

                            icon: const Icon(
                              Icons.copy,
                            ),

                            onPressed: () async {

                              await Clipboard.setData(
                                ClipboardData(
                                  text:
                                  generatedCode,
                                ),
                              );

                              if (!mounted) return;

                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(

                                const SnackBar(

                                  content: Text(
                                    'Invite code copied to clipboard',
                                  ),

                                ),

                              );

                            },

                          ),

                        ],

                      ),

                    ],

                  ),

                ),

              const SizedBox(
                height: 30,
              ),

              TextField(

                controller:
                codeController,

                decoration:
                nicsInput(
                  'Invite Code',
                ),

              ),

              const SizedBox(
                height: 16,
              ),

              ElevatedButton(

                onPressed:
                joinInvite,

                child: const Text(
                  'Join Partner',
                ),

              ),

            ],

          ),

        ),

      ),

    );

  }
}