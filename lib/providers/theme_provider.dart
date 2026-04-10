// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io'; // TAMBAHKAN INI DI PALING ATAS FILE
import '../models/attendance_model.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  static const String _key = 'is_dark_mode';

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _isDarkMode);
    notifyListeners();
  }
}

// class AuthProvider extends ChangeNotifier {
//   UserModel? _user;
//   bool _isLoggedIn = false;
//   bool _isLoading = false;

//   UserModel? get user => _user;
//   bool get isLoggedIn => _isLoggedIn;
//   bool get isLoading => _isLoading;

//   AuthProvider() {
//     _checkSession();
//   }

//   Future<void> _checkSession() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('auth_token');
//     if (token != null) {
//       // Simulate loading user from token
//       _user = UserModel(
//         id: '1',
//         name: prefs.getString('user_name') ?? 'Pengguna',
//         email: prefs.getString('user_email') ?? '',
//         role: prefs.getString('user_role') ?? 'Karyawan',
//         department: prefs.getString('user_dept') ?? 'Umum',
//       );
//       _isLoggedIn = true;
//       notifyListeners();
//     }
//   }

//   Future<bool> login(String email, String password) async {
//     _isLoading = true;
//     notifyListeners();

//     await Future.delayed(const Duration(seconds: 2)); // Simulate API call

//     // Demo credentials
//     if (email == 'demo@absensi.id' && password == 'password123') {
//       _user = UserModel(
//         id: '1',
//         name: 'Budi Santoso',
//         email: email,
//         role: 'Software Engineer',
//         department: 'Engineering',
//       );
//       _isLoggedIn = true;

//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('auth_token', 'demo_token_123');
//       await prefs.setString('user_name', _user!.name);
//       await prefs.setString('user_email', _user!.email);
//       await prefs.setString('user_role', _user!.role);
//       await prefs.setString('user_dept', _user!.department);

//       _isLoading = false;
//       notifyListeners();
//       return true;
//     }

//     _isLoading = false;
//     notifyListeners();
//     return false;
//   }

//   Future<void> logout() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     _user = null;
//     _isLoggedIn = false;
//     notifyListeners();
//   }
// }

