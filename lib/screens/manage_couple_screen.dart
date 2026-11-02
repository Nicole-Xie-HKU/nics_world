import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/couple_service.dart';

import '../widgets/nics_card.dart';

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
          '❤️ Manage Couple',
        ),

      ),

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

                  Icon(

                    Icons.favorite,

                    size: 60,

                    color:
                    Theme.of(context)
                        .colorScheme
                        .primary,

                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  const Text(

                    'Your Partner',

                    style: TextStyle(

                      fontSize: 22,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    partnerName,
                  ),

                ],

              ),

            ),

            const SizedBox(
              height: 16,
            ),

            NicsCard(

              child:
              Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(

                    '🔗 Invite Code',

                    style: TextStyle(

                      fontSize: 20,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  Row(

                    children: [

                      Expanded(

                        child:
                        SelectableText(

                          inviteCode.isEmpty

                              ? 'No invite code available'

                              : inviteCode,

                          style:
                          const TextStyle(
                            fontSize: 18,
                          ),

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
                                text:
                                inviteCode,
                              ),
                            );

                            if (!mounted) return;

                            ScaffoldMessenger.of(
                                context)
                                .showSnackBar(

                              const SnackBar(
                                content: Text(
                                  'Invite code copied',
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
              height: 16,
            ),

            SizedBox(

              width:
              double.infinity,

              child:
              ElevatedButton.icon(

                icon: const Icon(
                  Icons.sell,
                ),

                label: const Text(
                  'Manage Tags',
                ),

                onPressed: () {

                  if (!inCouple) {

                    ScaffoldMessenger.of(
                        context)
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

                onPressed:
                leaveCouple,

                child: const Text(
                  'Leave Couple',
                ),

              ),

            ),

          ],

        ),

      ),

    );

  }
}