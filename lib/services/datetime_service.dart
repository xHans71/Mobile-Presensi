// lib/services/datetime_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/datetime_session.dart';
import '../utils/api_config.dart';

class DatetimeService {
  static const String _keyDatetimeSession = 'datetime_session';

  /// Fetch remote session from dashboard/menu API
  static Future<DateTimeSession?> getRemoteSession(String nik, String compCode) async {
    try {
      final uri = Uri.parse('${ApiConfig.dashboardMenu}?nik=$nik&comp_code=$compCode');
      final response = await http.get(uri, headers: ApiConfig.headers).timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = jsonDecode(response.body);
        if (body['status'] == true && body['data'] != null) {
          final dtSession = DateTimeSession.fromJson(body['data']);
          await saveSession(dtSession);
          return dtSession;
        }
      }
    } catch (_) {
      // Just fallback to local session if network fails
    }
    return getSession();
  }

  /// Simpan semua data datetime session
  static Future<void> saveSession(DateTimeSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDatetimeSession, jsonEncode(session.toJson()));
  }

  /// Ambil datetime session yang tersimpan lokal
  static Future<DateTimeSession?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = prefs.getString(_keyDatetimeSession);
    if (sessionJson == null) return null;

    try {
      return DateTimeSession.fromJson(jsonDecode(sessionJson));
    } catch (_) {
      return null;
    }
  }

  /// Hapus semua datetime session
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDatetimeSession);
  }
}
