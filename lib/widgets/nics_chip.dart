import 'package:flutter/material.dart';

class NicsChip extends StatelessWidget {

  final String label;

  const NicsChip({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {

    return Chip(

      label: Text(label),

      backgroundColor:
      Colors.pink.shade50,

      side: BorderSide(
        color: Colors.pink.shade100,
      ),

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          20,
        ),
      ),

    );

  }

}