import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeCustomProvider extends ChangeNotifier {
  static const String _keyBgColor = 'home_bg_color';
  static const String _keyBgPattern = 'home_bg_pattern';
  
  String _bgColor = 'gradient_blue';
  String _bgPattern = 'none';

  String get bgColor => _bgColor;
  String get bgPattern => _bgPattern;

  HomeCustomProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _bgColor = prefs.getString(_keyBgColor) ?? 'gradient_blue';
    _bgPattern = prefs.getString(_keyBgPattern) ?? 'none';
    notifyListeners();
  }

  Future<void> setBgColor(String color) async {
    _bgColor = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBgColor, color);
    notifyListeners();
  }

  Future<void> setBgPattern(String pattern) async {
    _bgPattern = pattern;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBgPattern, pattern);
    notifyListeners();
  }
}
