import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/coupon_service.dart';
import '../services/tags_service.dart';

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
        title: const Text("Create Coupon"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: "Description",
              ),
            ),

            const SizedBox(height: 24),

            //const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tags',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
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

                    return FilterChip(
                      label: Text(tag),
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
              onPressed: pickExpiryDate,
              child: const Text(
                'Select Expiry Date',
              ),
            ),

            const SizedBox(height: 8),

            Text(
              selectedExpiryDate == null
                  ? 'No expiry date selected'
                  : 'Expires: '
                  '${selectedExpiryDate!.day}/'
                  '${selectedExpiryDate!.month}/'
                  '${selectedExpiryDate!.year}',
            ),

            ElevatedButton(
              onPressed: createCoupon,
              child: const Text("Create Coupon"),
            ),
          ],
        ),
      ),
    );
  }
}