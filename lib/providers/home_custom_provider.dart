import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mode tampilan section bawah Home Screen
enum HomeDisplayMode {
  riwayat, // Tampilkan daftar riwayat absensi (default)
  grafik, // Tampilkan grafik bar (tahunan) + pie chart (periode)
}

class HomeCustomProvider extends ChangeNotifier {
  static const String _keyBgColor = 'home_bg_color';
  static const String _keyBgPattern = 'home_bg_pattern';
  static const String _keyHomeImagePath = 'home_bg_image_path';
  static const String _keyProfileImagePath = 'profile_bg_image_path';
  static const String _keyDisplayMode = 'home_display_mode';

  String _bgColor = 'gradient_blue';
  String _bgPattern = 'none';
  String? _homeImagePath;
  String? _profileImagePath;
  HomeDisplayMode _displayMode = HomeDisplayMode.riwayat;

  String get bgColor => _bgColor;
  String get bgPattern => _bgPattern;
  String? get homeImagePath => _homeImagePath;
  String? get profileImagePath => _profileImagePath;
  HomeDisplayMode get displayMode => _displayMode;

  bool get showGrafik => _displayMode == HomeDisplayMode.grafik;
  bool get showRiwayat => _displayMode == HomeDisplayMode.riwayat;

  HomeCustomProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _bgColor = prefs.getString(_keyBgColor) ?? 'gradient_blue';
    _bgPattern = prefs.getString(_keyBgPattern) ?? 'none';

    final homePath = prefs.getString(_keyHomeImagePath);
    if (homePath != null && File(homePath).existsSync()) {
      _homeImagePath = homePath;
    }

    final profilePath = prefs.getString(_keyProfileImagePath);
    if (profilePath != null && File(profilePath).existsSync()) {
      _profileImagePath = profilePath;
    }

    final modeStr = prefs.getString(_keyDisplayMode) ?? 'riwayat';
    _displayMode =
        modeStr == 'grafik' ? HomeDisplayMode.grafik : HomeDisplayMode.riwayat;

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

  Future<void> setDisplayMode(HomeDisplayMode mode) async {
    _displayMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyDisplayMode,
      mode == HomeDisplayMode.grafik ? 'grafik' : 'riwayat',
    );
    notifyListeners();
  }

  /// Ambil gambar dari galeri dan simpan ke internal storage untuk background Home
  Future<bool> pickHomeImage() async {
    final path = await _pickAndSaveImage('home_background');
    if (path != null) {
      _homeImagePath = path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyHomeImagePath, path);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Ambil gambar dari galeri dan simpan ke internal storage untuk background Profil
  Future<bool> pickProfileImage() async {
    final path = await _pickAndSaveImage('profile_background');
    if (path != null) {
      _profileImagePath = path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyProfileImagePath, path);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Hapus background image Home
  Future<void> clearHomeImage() async {
    if (_homeImagePath != null) {
      final file = File(_homeImagePath!);
      if (file.existsSync()) file.deleteSync();
      _homeImagePath = null;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHomeImagePath);
    notifyListeners();
  }

  /// Hapus background image Profil
  Future<void> clearProfileImage() async {
    if (_profileImagePath != null) {
      final file = File(_profileImagePath!);
      if (file.existsSync()) file.deleteSync();
      _profileImagePath = null;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyProfileImagePath);
    notifyListeners();
  }

  /// Internal: buka image picker, copy file ke documents directory, return path
  Future<String?> _pickAndSaveImage(String fileName) async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
      );

      if (picked == null) return null;

      final appDir = await getApplicationDocumentsDirectory();
      final targetPath = '${appDir.path}/$fileName.jpg';
      await File(picked.path).copy(targetPath);
      return targetPath;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }
}
