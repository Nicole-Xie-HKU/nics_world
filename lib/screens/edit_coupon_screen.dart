import 'package:flutter/material.dart';

import '../services/coupon_service.dart';

class EditCouponScreen extends StatefulWidget {
  final String couponId;
  final String title;
  final String description;

  const EditCouponScreen({
    super.key,
    required this.couponId,
    required this.title,
    required this.description,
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
  }

  Future<void> saveCoupon() async {
    await couponService.updateCoupon(
      couponId: widget.couponId,
      title: titleController.text.trim(),
      description:
      descriptionController.text.trim(),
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

            const SizedBox(height: 24),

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