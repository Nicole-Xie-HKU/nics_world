import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_palettes.dart';
import 'app_theme.dart';

class ThemeNotifier extends ChangeNotifier {

  String currentTheme = 'romantic';

  ThemeData _theme =
  AppTheme.buildTheme(
    AppPalettes.romantic,
  );

  ThemeData get theme => _theme;

  Future<void> setRomantic() async {

    currentTheme = 'romantic';

    _theme = AppTheme.buildTheme(
      AppPalettes.romantic,
    );

    final user =
        FirebaseAuth.instance.currentUser;

    if (user != null) {

      await saveTheme(
        user.uid,
        currentTheme,
      );

    }

    notifyListeners();

  }

  Future<void> setMidnight() async {

    currentTheme = 'midnight';

    _theme = AppTheme.buildTheme(
      AppPalettes.midnight,
    );

    final user =
        FirebaseAuth.instance.currentUser;

    if (user != null) {

      await saveTheme(
        user.uid,
        currentTheme,
      );

    }

    notifyListeners();

  }

  Future<void> setLavender() async {

    currentTheme = 'lavender';

    _theme = AppTheme.buildTheme(
      AppPalettes.lavender,
    );

    final user =
        FirebaseAuth.instance.currentUser;

    if (user != null) {

      await saveTheme(
        user.uid,
        currentTheme,
      );

    }

    notifyListeners();

  }

  Future<void> setMatcha() async {

    currentTheme = 'matcha';

    _theme = AppTheme.buildTheme(
      AppPalettes.matcha,
    );

    final user =
        FirebaseAuth.instance.currentUser;

    if (user != null) {

      await saveTheme(
        user.uid,
        currentTheme,
      );

    }

    notifyListeners();

  }

  Future<void> setFall() async {

    currentTheme = 'fall';

    _theme = AppTheme.buildTheme(
      AppPalettes.fall,
    );

    final user =
        FirebaseAuth.instance.currentUser;

    if (user != null) {

      await saveTheme(
        user.uid,
        currentTheme,
      );

    }

    notifyListeners();

  }

  void resetTheme() {

    currentTheme = 'romantic';

    _theme = AppTheme.buildTheme(
      AppPalettes.romantic,
    );

    notifyListeners();

  }

  Future<void> saveTheme(
      String uid,
      String theme,
      ) async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setString(
      'theme_$uid',
      theme,
    );

  }

  Future<void> loadTheme(
      String uid,
      ) async {

    final prefs =
    await SharedPreferences.getInstance();

    final savedTheme =
        prefs.getString(
          'theme_$uid',
        ) ??
            'romantic';

    switch (savedTheme) {

      case 'midnight':
        await setMidnight();
        break;

      case 'lavender':
        await setLavender();
        break;

      case 'matcha':
        await setMatcha();
        break;

      case 'fall':
        await setFall();
        break;

      default:
        await setRomantic();

    }

  }

}