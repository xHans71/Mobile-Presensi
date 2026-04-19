// lib/services/overtime_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/overtime_model.dart';

class OvertimeService {
  static const String _key = 'overtime_records';
  static const String _keyActiveId = 'overtime_active_id';

  static Future<List<OvertimeRecord>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => OvertimeRecord.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveAll(List<OvertimeRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  static Future<void> save(OvertimeRecord record) async {
    final records = await getAll();
    final index = records.indexWhere((r) => r.id == record.id);
    if (index >= 0) {
      records[index] = record;
    } else {
      records.add(record);
    }
    await saveAll(records);
  }

  static Future<void> delete(String id) async {
    final records = await getAll();
    records.removeWhere((r) => r.id == id);
    await saveAll(records);
  }

  // Active session persistence
  static Future<void> setActiveId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_keyActiveId);
    } else {
      await prefs.setString(_keyActiveId, id);
    }
  }

  static Future<String?> getActiveId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveId);
  }
}
