// lib/providers/overtime_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/overtime_model.dart';
import '../services/overtime_service.dart';
import '../services/notification_service.dart';

class OvertimeProvider extends ChangeNotifier {
  List<OvertimeRecord> _records = [];
  Timer? _tickTimer;
  String? _activeId;

  List<OvertimeRecord> get records => _records..sort((a, b) => b.date.compareTo(a.date));
  String? get activeId => _activeId;
  OvertimeRecord? get activeRecord => 
      _activeId != null ? _records.firstWhere((r) => r.id == _activeId) : null;

  OvertimeProvider() {
    loadRecords();
  }

  Future<void> loadRecords() async {
    _records = await OvertimeService.getAll();
    _activeId = await OvertimeService.getActiveId();

    // Check for pending actions from background notifications
    final prefs = await SharedPreferences.getInstance();
    final pendingAction = prefs.getString('pending_overtime_action');
    if (pendingAction != null && _activeId != null) {
      await prefs.remove('pending_overtime_action');
      if (pendingAction == 'pause') {
        await pauseTimer(_activeId!);
      } else if (pendingAction == 'play') {
        await startTimer(_activeId!);
      } else if (pendingAction == 'stop') {
        await endTimer(_activeId!);
      }
    }

    if (_activeId != null) {
      _startTickTimer();
    }
    notifyListeners();
  }

  Future<void> addRecord(OvertimeRecord record) async {
    _records.add(record);
    await OvertimeService.save(record);
    if (record.status == OvertimeStatus.berjalan) {
      _activeId = record.id;
      await OvertimeService.setActiveId(_activeId);
      _startTickTimer();
      _updateNotification(record); // Tampilkan notif
    }
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    if (_activeId == id) {
      _stopTickTimer();
      _activeId = null;
      await OvertimeService.setActiveId(null);
      await NotificationService.cancelOvertimeNotification();
    }
    _records.removeWhere((r) => r.id == id);
    await OvertimeService.delete(id);
    notifyListeners();
  }

  Future<void> startTimer(String id) async {
    // Pastikan tidak ada lembur lain yang sedang berjalan
    if (_activeId != null && _activeId != id) {
      await pauseTimer(_activeId!);
    }

    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;

    var record = _records[index];
    final newSession = OvertimeSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(),
    );

    record = record.copyWith(
      status: OvertimeStatus.berjalan,
      sessions: [...record.sessions, newSession],
    );

    _records[index] = record;
    _activeId = id;
    await OvertimeService.save(record);
    await OvertimeService.setActiveId(id);
    
    _startTickTimer();
    _updateNotification(record); // Update notif saat mulai
    notifyListeners();
  }

  Future<void> pauseTimer(String id) async {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;

    var record = _records[index];
    if (record.sessions.isNotEmpty && record.sessions.last.endTime == null) {
      final lastSession = record.sessions.last;
      final updatedSession = OvertimeSession(
        id: lastSession.id,
        startTime: lastSession.startTime,
        endTime: DateTime.now(),
      );
      
      final updatedSessions = List<OvertimeSession>.from(record.sessions);
      updatedSessions[updatedSessions.length - 1] = updatedSession;
      
      record = record.copyWith(
        status: OvertimeStatus.dijeda,
        sessions: updatedSessions,
      );

      _records[index] = record;
      await OvertimeService.save(record);
    }

    _stopTickTimer();
    _updateNotification(record, isPaused: true);
    notifyListeners();
  }

  Future<void> endTimer(String id) async {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;

    var record = _records[index];
    final updatedSessions = List<OvertimeSession>.from(record.sessions);

    if (updatedSessions.isNotEmpty && updatedSessions.last.endTime == null) {
      final lastSession = updatedSessions.last;
      updatedSessions[updatedSessions.length - 1] = OvertimeSession(
        id: lastSession.id,
        startTime: lastSession.startTime,
        endTime: DateTime.now(),
      );
    }

    record = record.copyWith(
      status: OvertimeStatus.selesai,
      sessions: updatedSessions,
    );

    _records[index] = record;
    _activeId = null;
    await OvertimeService.save(record);
    await OvertimeService.setActiveId(null);
    
    _stopTickTimer();
    await NotificationService.cancelOvertimeNotification();
    notifyListeners();
  }

  Future<void> updateNotes(String id, String notes) async {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;

    _records[index] = _records[index].copyWith(notes: notes);
    await OvertimeService.save(_records[index]);
    notifyListeners();
  }

  void _startTickTimer() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Hanya notifyListeners untuk update UI
      notifyListeners();
    });
  }

  void _stopTickTimer() {
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  void _updateNotification(OvertimeRecord record, {bool isPaused = false}) {
    // Hitung "virtual" startTime agar chronometer sinkron dengan total durasi
    // Virtual Start = Sekarang - Total Durasi yang sudah terkumpul
    final now = DateTime.now();
    final virtualStart = now.subtract(record.totalDuration);

    NotificationService.showOvertimeNotification(
      title: record.title,
      startTime: isPaused ? null : virtualStart,
      isPaused: isPaused,
    );
  }

  // Helpers
  String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}j ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  Map<String, List<OvertimeRecord>> getRecordsByDate(int month, int year) {
    final filtered = _records.where((r) => r.date.month == month && r.date.year == year).toList();
    final Map<String, List<OvertimeRecord>> grouped = {};
    for (var r in filtered) {
      final dateKey = 
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}';
      if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
      grouped[dateKey]!.add(r);
    }
    return grouped;
  }

  // Stats
  Duration getTotalDuration(int month, int year) {
    return _records
        .where((r) => r.date.month == month && r.date.year == year)
        .fold(Duration.zero, (sum, r) => sum + r.totalDuration);
  }

  int getTotalCount(int month, int year) {
    return _records.where((r) => r.date.month == month && r.date.year == year).length;
  }

  Duration get totalDurationAllTime => 
      _records.fold(Duration.zero, (sum, r) => sum + r.totalDuration);

  @override
  void dispose() {
    _stopTickTimer();
    super.dispose();
  }
}
