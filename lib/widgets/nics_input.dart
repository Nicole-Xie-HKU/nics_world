import 'package:flutter/material.dart';

InputDecoration nicsInput(
    String label,
    ) {

  return InputDecoration(

    labelText: label,

    filled: true,

    fillColor: Colors.white,

    border: OutlineInputBorder(

      borderRadius:
      BorderRadius.circular(16),

      borderSide: BorderSide.none,

    ),

  );

}