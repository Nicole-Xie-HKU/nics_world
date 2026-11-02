import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/coupon_service.dart';
import '../services/tags_service.dart';

import '../widgets/nics_card.dart';
import '../widgets/nics_input.dart';

import '../widgets/nics_filter_chip.dart';

class CreateCouponScreen extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final List<String>? initialTags;

  const CreateCouponScreen({
    super.key,
    this.initialTitle,
    this.initialDescription,
    this.initialTags,
  });

  @override
  State<CreateCouponScreen> createState() =>
      _CreateCouponScreenState();
}

class _CreateCouponScreenState
    extends State<CreateCouponScreen> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final couponService = CouponService();
  final tagService = TagService();
  DateTime? selectedExpiryDate;

  List<String> selectedTags = [];

  Future<void> pickExpiryDate() async {
    final pickedDate =
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 3650),
      ),
    );

    if (pickedDate != null) {
      setState(() {
        selectedExpiryDate = pickedDate;
      });
    }
  }

  Future<void> createCoupon() async {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a coupon title.',
          ),
        ),
      );
      return;
    }
    try {
      await couponService.createCoupon(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        tags: selectedTags,
        expiryDate: selectedExpiryDate,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coupon created ❤️'),
        ),
      );

      titleController.clear();
      descriptionController.clear();

      setState(() {
        selectedExpiryDate = null;
        selectedTags.clear();
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  void initState() {
    super.initState();

    titleController.text =
        widget.initialTitle ?? '';

    descriptionController.text =
        widget.initialDescription ?? '';

    selectedTags =
    List<String>.from(
      widget.initialTags ?? [],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "❤️ Create Coupon",
        ),

      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: NicsCard(

          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: nicsInput(
                "Coupon Title",
              ),
            ),

            const SizedBox(height: 12),

            TextField(

              controller:
              descriptionController,

              maxLines: 4,
              decoration: nicsInput(
                "Description",
              ),
            ),

            const SizedBox(height: 24),

            //const SizedBox(height: 24),

            const Text(
              '🏷 Tags',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),

            ),

            const SizedBox(height: 8),

            StreamBuilder<QuerySnapshot>(
              stream: tagService.getTags(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final tags = snapshot.data!.docs;

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((doc) {

                    final tag =
                    doc['name'].toString();

                    final isSelected =
                    selectedTags.contains(tag);

                    return NicsFilterChip(
                      label: tag,
                      selected: isSelected,
                      onSelected: (selected) {

                        setState(() {

                          if (selected) {
                            selectedTags.add(tag);
                          } else {
                            selectedTags.remove(tag);
                          }

                        });

                      },
                    );

                  }).toList(),
                );
              },
            ),

            ElevatedButton(

              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.white,

                foregroundColor:
                Colors.black87,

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
              pickExpiryDate,
              child: const Text(
                'Select Expiry Date',
              ),
            ),

            const SizedBox(height: 8),

            Container(

              padding:
              const EdgeInsets.all(12),

              decoration: BoxDecoration(

                color:
                Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.12),


                borderRadius:
                BorderRadius.circular(
                  16,
                ),

              ),

              child: Text(

                selectedExpiryDate == null

                    ? 'No expiry date selected'

                    : 'Expires: '
                    '${selectedExpiryDate!.day}/'
                    '${selectedExpiryDate!.month}/'
                    '${selectedExpiryDate!.year}',

              ),

            ),

            const SizedBox(height: 8),

          SizedBox(

            width:
            double.infinity,

            child:
            ElevatedButton(

              onPressed:
              createCoupon,

              child: const Text(
                "Create Coupon ❤️",
              ),

            ),

          ),
          ],
          ),
        ),
      ),
    );
  }
}