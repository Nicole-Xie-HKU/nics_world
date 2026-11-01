import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/couple_service.dart';

class ManageCoupleScreen extends StatefulWidget {
  const ManageCoupleScreen({super.key});

  @override
  State<ManageCoupleScreen> createState() =>
      _ManageCoupleScreenState();
}

class _ManageCoupleScreenState
    extends State<ManageCoupleScreen> {

  final coupleService = CoupleService();

  String partnerName = '';
  String inviteCode = '';
  bool inCouple = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final info =
      await coupleService.getManageCoupleInfo();

      if (!mounted) return;

      setState(() {
        partnerName = info['partnerName'];
        inviteCode = info['inviteCode'];
        inCouple = true;
      });
    } catch (_) {

      if (!mounted) return;

      setState(() {
        partnerName = 'Not linked';
        inviteCode = '';
        inCouple = false;
      });
    }
  }

  Future<void> leaveCouple() async {

    if (!inCouple) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'You must be linked to a couple to use this feature.',
          ),
        ),
      );
      return;
    }

    final confirmed =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Leave Couple?',
          ),
          content: const Text(
            'You will lose access to this relationship 💔, '
                'but your partner, coupons, tags and invite code '
                'will remain untouched.',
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
                'Leave Couple',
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

      await coupleService.leaveCouple();

      if (!mounted) return;

      setState(() {
        inCouple = false;
        partnerName = 'Not linked';
        inviteCode = '';
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'You have left the couple.',
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Couple',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [

            Text(
              '❤️ Partner ❤️',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 8),

            Text(
              partnerName,
            ),

            const SizedBox(height: 24),

            Text(
              '🔗 Invite Code 🔗',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 8),

            Row(
              children: [

                Expanded(
                  child: SelectableText(
                    inviteCode.isEmpty
                        ? 'No invite code available'
                        : inviteCode,
                  ),
                ),

                if (inviteCode.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.copy,
                    ),
                    onPressed: () async {

                      await Clipboard.setData(
                        ClipboardData(
                          text: inviteCode,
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

            const SizedBox(height: 24),

            Text(
              '🏷️ Tag Management 🏷️',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () {

                if (!inCouple) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'You must be linked to a couple to manage tags.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pushNamed(
                  context,
                  '/manageTags',
                );
              },
              child: const Text(
                'Manage Tags',
              ),
            ),

            const SizedBox(height: 24),

            Text(
              '⚠️ Relationship Actions ⚠️',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: leaveCouple,
              child: const Text(
                'Leave Couple',
              ),
            ),

          ],
        ),
      ),
    );
  }
}