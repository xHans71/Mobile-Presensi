import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  bool _checkInReminder = true;
  bool _checkOutReminder = false;

  bool get checkInReminder => _checkInReminder;
  bool get checkOutReminder => _checkOutReminder;

  NotificationProvider() {
    _loadSettings();
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _checkInReminder = prefs.getBool('checkInReminder') ?? true;
    _checkOutReminder = prefs.getBool('checkOutReminder') ?? false;

    // Re-schedule to ensure they are active in system
    if (_checkInReminder) _rescheduleCheckIn();
    if (_checkOutReminder) _rescheduleCheckOut();

    notifyListeners();
  }

  Future<void> _rescheduleCheckIn() async {
    await NotificationService.scheduleNotification(
      id: 101,
      title: 'Sudah di Kantor? 🏢',
      body: 'Jangan lupa untuk melakukan Check-in absensi sekarang!',
      hour: 8,
      minute: 0,
    );
  }

  Future<void> _rescheduleCheckOut() async {
    await NotificationService.scheduleNotification(
      id: 102,
      title: 'Waktunya Pulang! ⏰',
      body: 'Jangan lupa Check-out untuk mencatat jam kerja hari ini.',
      hour: 17,
      minute: 0,
    );
  }

  Future<void> toggleCheckIn(bool value) async {
    _checkInReminder = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('checkInReminder', value);
    
    if (value) {
      // Meminta izin penuh jika diaktifkan
      await NotificationService.requestFullPermissions();
      await _rescheduleCheckIn();
      await NotificationService.showInstantNotification(
        id: 9991,
        title: 'Notifikasi',
        body: 'Pengingat Check-in diaktifkan ✅',
      );
    } else {
      await NotificationService.cancelNotification(101);
      await NotificationService.showInstantNotification(
        id: 9991,
        title: 'Notifikasi',
        body: 'Pengingat dinonaktifkan 🔕',
      );
    }
    notifyListeners();
  }

  Future<void> toggleCheckOut(bool value) async {
    _checkOutReminder = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('checkOutReminder', value);
    
    if (value) {
      // Meminta izin penuh jika diaktifkan
      await NotificationService.requestFullPermissions();
      await _rescheduleCheckOut();
      await NotificationService.showInstantNotification(
        id: 9992,
        title: 'Notifikasi',
        body: 'Pengingat Check-out diaktifkan ✅',
      );
    } else {
      await NotificationService.cancelNotification(102);
      await NotificationService.showInstantNotification(
        id: 9992,
        title: 'Notifikasi',
        body: 'Pengingat dinonaktifkan 🔕',
      );
    }
    notifyListeners();
  }
}