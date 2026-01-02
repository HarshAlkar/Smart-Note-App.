import 'package:flutter/material.dart';

class ThemeNotifier extends ValueNotifier<bool> {
  ThemeNotifier() : super(false);

  void toggleTheme() {
    value = !value;
  }

  void setDarkMode(bool isDark) {
    value = isDark;
  }
}

