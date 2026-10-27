import 'package:flutter/material.dart';
import '../services/coupon_service.dart';

class CreateCouponScreen extends StatefulWidget {
  const CreateCouponScreen({super.key});

  @override
  State<CreateCouponScreen> createState() =>
      _CreateCouponScreenState();
}

class _CreateCouponScreenState
    extends State<CreateCouponScreen> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final couponService = CouponService();

  Future<void> createCoupon() async {
    try {
      await couponService.createCoupon(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coupon created ❤️'),
        ),
      );

      titleController.clear();
      descriptionController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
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