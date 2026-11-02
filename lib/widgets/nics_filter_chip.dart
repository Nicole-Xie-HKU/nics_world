import 'package:flutter/material.dart';

class NicsFilterChip extends StatelessWidget {

  final String label;
  final bool selected;
  final Function(bool) onSelected;

  const NicsFilterChip({

    super.key,

    required this.label,
    required this.selected,
    required this.onSelected,

  });

  @override
  Widget build(BuildContext context) {

    return FilterChip(

      label: Text(label),

      selected: selected,

      onSelected: onSelected,

      selectedColor:
      Colors.pink.shade200,

      backgroundColor:
      Colors.pink.shade50,

      checkmarkColor:
      Colors.white,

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