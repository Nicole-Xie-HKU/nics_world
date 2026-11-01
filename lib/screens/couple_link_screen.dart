import 'package:flutter/material.dart';
import '../services/couple_service.dart';
import 'package:flutter/services.dart';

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
        title: const Text('Link Partner'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: createInvite,
              child: const Text('Generate Invite Code'),
            ),

            const SizedBox(height: 20),

            if (generatedCode.isNotEmpty)

              Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [

                  Flexible(
                    child: SelectableText(
                      generatedCode,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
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
                          text: generatedCode,
                        ),
                      );

                      if (!mounted) return;

                      ScaffoldMessenger.of(context)
                          .showSnackBar(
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

            const SizedBox(height: 30),

            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Invite Code',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: joinInvite,
              child: const Text('Join Partner'),
            ),
          ],
        ),
      ),
    );
  }
}