import 'package:flutter/material.dart';

import 'theme_palette.dart';

class AppTheme {

  static ThemeData buildTheme(
      ThemePalette palette,
      ) {

    return ThemeData(

      useMaterial3: true,

      scaffoldBackgroundColor:
      palette.background,

      colorScheme: ColorScheme.fromSeed(

        seedColor:
        palette.primary,

        primary:
        palette.primary,

        surface:
        palette.card,

      ),

      appBarTheme: AppBarTheme(

        backgroundColor:
        palette.primary,

        foregroundColor:
        Colors.white,

        centerTitle: true,

        elevation: 0,

      ),

      elevatedButtonTheme:
      ElevatedButtonThemeData(

        style:
        ElevatedButton.styleFrom(

          backgroundColor:
          palette.primary,

          foregroundColor:
          Colors.white,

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

      ),

      inputDecorationTheme:
      InputDecorationTheme(

        filled: true,

        fillColor:
        Colors.white,

        border:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            16,
          ),

          borderSide:
          BorderSide.none,

        ),

        enabledBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            16,
          ),

          borderSide:
          BorderSide.none,

        ),

        focusedBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            16,
          ),

          borderSide:
          BorderSide(
            color:
            palette.primary,
          ),

        ),

      ),

      cardTheme: CardThemeData(

        color:
        palette.card,

        elevation: 4,

        shape:
        RoundedRectangleBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

        ),

      ),

      floatingActionButtonTheme:
      FloatingActionButtonThemeData(

        backgroundColor:
        palette.primary,

        foregroundColor:
        Colors.white,

      ),

      chipTheme: ChipThemeData(

        backgroundColor:
        palette.primary.withValues(
          alpha: 0.10,
        ),

        selectedColor:
        palette.primary.withValues(
          alpha: 0.40,
        ),

        shape:
        RoundedRectangleBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

        ),

      ),

    );

  }

}