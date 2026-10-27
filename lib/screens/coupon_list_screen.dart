import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/coupon_service.dart';

class CouponListScreen extends StatelessWidget {
  CouponListScreen({super.key});

  final couponService = CouponService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupons'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: couponService.getCoupons(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Link a partner to view shared coupons ❤️',
              ),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No coupons yet ❤️'),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final coupon =
              docs[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(
                    coupon['title'] ?? '',
                  ),
                  subtitle: Text(
                    coupon['description'] ?? '',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}