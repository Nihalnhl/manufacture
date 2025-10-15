import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool isDarkMode;

  ThemeProvider({this.isDarkMode = false});

  void toggleTheme(bool value) {
    isDarkMode = value;
    notifyListeners();
  }
}
