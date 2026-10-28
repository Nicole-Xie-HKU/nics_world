import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/coupon_service.dart';
import '../services/tags_service.dart';

class EditCouponScreen extends StatefulWidget {
  final String couponId;
  final String title;
  final String description;
  final DateTime? expiryDate;
  final List<dynamic> tags;

  const EditCouponScreen({
    super.key,
    required this.couponId,
    required this.title,
    required this.description,
    required this.expiryDate,
    required this.tags,
  });

  @override
  State<EditCouponScreen> createState() =>
      _EditCouponScreenState();
}

class _EditCouponScreenState
    extends State<EditCouponScreen> {

  late TextEditingController titleController;
  late TextEditingController descriptionController;

  final couponService = CouponService();
  final tagService = TagService();
  DateTime? selectedExpiryDate;

  List<String> selectedTags = [];

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(
          text: widget.title,
        );

    descriptionController =
        TextEditingController(
          text: widget.description,
        );
    selectedExpiryDate = widget.expiryDate;

    selectedTags =
        widget.tags
            .map((e) => e.toString())
            .toList();
  }

  Future<void> pickExpiryDate() async {
    final pickedDate =
    await showDatePicker(
      context: context,
      initialDate:
      selectedExpiryDate ??
          DateTime.now(),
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

  Future<void> saveCoupon() async {
    await couponService.updateCoupon(
      couponId: widget.couponId,
      title: titleController.text.trim(),
      description:
      descriptionController.text.trim(),
      tags: selectedTags,
      expiryDate: selectedExpiryDate,
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Coupon',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration:
              const InputDecoration(
                labelText: 'Title',
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller:
              descriptionController,
              decoration:
              const InputDecoration(
                labelText:
                'Description',
              ),
            ),

            const SizedBox(height: 12),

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

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: pickExpiryDate,
              child: const Text(
                'Change Expiry Date',
              ),
            ),

            const SizedBox(height: 8),

            Text(
              selectedExpiryDate == null
                  ? 'No expiry date'
                  : 'Expires: '
                  '${selectedExpiryDate!.day}/'
                  '${selectedExpiryDate!.month}/'
                  '${selectedExpiryDate!.year}',
            ),

            if (selectedExpiryDate != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedExpiryDate = null;
                  });
                },
                child: const Text(
                  'Remove Expiry Date',
                ),
              ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: saveCoupon,
              child: const Text(
                'Save Changes',
              ),
            ),

          ],
        ),
      ),
    );
  }
}