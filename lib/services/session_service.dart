// lib/services/session_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_session.dart';

class SessionService {
  static const String _keySession = 'user_session';
  static const String _keyToken = 'konci_seuneu';
  static const String _keyIsLoggedIn = 'is_logged_in';

  /// Simpan semua data session setelah login berhasil
  static Future<void> saveSession(UserSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySession, jsonEncode(session.toJson()));
    await prefs.setString(_keyToken, session.konci_seuneu);
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  /// Ambil session yang tersimpan
  static Future<UserSession?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = prefs.getString(_keySession);
    if (sessionJson == null) return null;

    try {
      return UserSession.fromJson(jsonDecode(sessionJson));
    } catch (_) {
      return null;
    }
  }

  /// Ambil token saja (untuk request API selanjutnya)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Hapus semua session (logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySession);
    await prefs.remove(_keyToken);
    await prefs.setBool(_keyIsLoggedIn, false);
  }
}
