import 'package:flutter/material.dart';
import 'package:chat/Themes/DarkTheme.dart';
import 'package:chat/Themes/LightTheme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _themeData = lightMode;

  ThemeData get themeData => _themeData;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _themeData = isDarkMode ? darkMode : lightMode;
    notifyListeners();
  }

  Future<void> _saveTheme(bool isDarkMode) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }

  void toggleTheme() {
    _themeData = _themeData == lightMode ? darkMode : lightMode;
    _saveTheme(_themeData == darkMode);
    notifyListeners();
  }

  bool get isDarkMode => _themeData == darkMode; // Define the isDarkMode getter
}
