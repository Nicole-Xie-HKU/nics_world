import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/coupon_service.dart';
import '../services/tags_service.dart';

import '../widgets/nics_card.dart';
import '../widgets/nics_input.dart';

import '../widgets/nics_chip.dart';
import '../widgets/nics_filter_chip.dart';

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
          '❤️ Edit Coupon',
        ),

      ),

      body:
      SingleChildScrollView(

        padding:
        const EdgeInsets.all(20),

        child:
        NicsCard(

          child:
          Column(

            crossAxisAlignment:
            CrossAxisAlignment.stretch,

            children: [

              TextField(

                controller:
                titleController,

                decoration:
                nicsInput(
                  'Coupon Title',
                ),

              ),

              const SizedBox(
                height: 16,
              ),

              TextField(

                controller:
                descriptionController,

                maxLines: 4,

                decoration:
                nicsInput(
                  'Description',
                ),

              ),

              const SizedBox(
                height: 24,
              ),

              const Text(

                '🏷 Tags',

                style: TextStyle(

                  fontSize: 20,

                  fontWeight:
                  FontWeight.bold,

                ),

              ),

              const SizedBox(
                height: 12,
              ),

              StreamBuilder<QuerySnapshot>(

                stream:
                tagService.getTags(),

                builder:
                    (context, snapshot) {

                  if (!snapshot.hasData) {

                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );

                  }

                  final tags =
                      snapshot.data!.docs;

                  return Wrap(

                    spacing: 8,
                    runSpacing: 8,

                    children:
                    tags.map((doc) {

                      final tag =
                      doc['name']
                          .toString();

                      final isSelected =
                      selectedTags.contains(
                        tag,
                      );

                      return NicsFilterChip(

                        label: tag,

                        selected:
                        isSelected,

                        onSelected:
                            (selected) {

                          setState(() {

                            if (selected) {

                              selectedTags.add(
                                tag,
                              );

                            } else {

                              selectedTags.remove(
                                tag,
                              );

                            }

                          });

                        },

                      );

                    }).toList(),

                  );

                },

              ),

              const SizedBox(
                height: 24,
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
                  'Change Expiry Date',
                ),

              ),

              const SizedBox(
                height: 12,
              ),

              Container(

                padding:
                const EdgeInsets.all(
                  12,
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

              if (selectedExpiryDate != null)

                Padding(

                  padding:
                  const EdgeInsets.only(
                    top: 8,
                  ),

                  child:
                  TextButton(

                    onPressed: () {

                      setState(() {

                        selectedExpiryDate =
                        null;

                      });

                    },

                    child: const Text(
                      'Remove Expiry Date',
                    ),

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

                  onPressed:
                  saveCoupon,

                  child: const Text(
                    'Save Changes ❤️',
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