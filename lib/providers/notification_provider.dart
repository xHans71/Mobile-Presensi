import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  bool _checkInReminder = true;
  bool _checkOutReminder = false;

  // Jam kustom untuk reminder (default: 08:00 & 17:00)
  int _checkInHour = 8;
  int _checkInMinute = 0;
  int _checkOutHour = 17;
  int _checkOutMinute = 0;

  bool get checkInReminder => _checkInReminder;
  bool get checkOutReminder => _checkOutReminder;
  int get checkInHour => _checkInHour;
  int get checkInMinute => _checkInMinute;
  int get checkOutHour => _checkOutHour;
  int get checkOutMinute => _checkOutMinute;

  /// Label waktu untuk ditampilkan di UI (format HH:mm)
  String get checkInTimeLabel =>
      '${_checkInHour.toString().padLeft(2, '0')}:${_checkInMinute.toString().padLeft(2, '0')} WIB';
  String get checkOutTimeLabel =>
      '${_checkOutHour.toString().padLeft(2, '0')}:${_checkOutMinute.toString().padLeft(2, '0')} WIB';

  NotificationProvider() {
    _loadSettings();
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _checkInReminder = prefs.getBool('checkInReminder') ?? true;
    _checkOutReminder = prefs.getBool('checkOutReminder') ?? false;
    _checkInHour = prefs.getInt('checkInHour') ?? 8;
    _checkInMinute = prefs.getInt('checkInMinute') ?? 0;
    _checkOutHour = prefs.getInt('checkOutHour') ?? 17;
    _checkOutMinute = prefs.getInt('checkOutMinute') ?? 0;

    // Re-schedule untuk memastikan aktif di sistem
    if (_checkInReminder) _rescheduleCheckIn();
    if (_checkOutReminder) _rescheduleCheckOut();

    notifyListeners();
  }

  Future<void> _rescheduleCheckIn() async {
    await NotificationService.scheduleNotification(
      id: 101,
      title: 'Sudah di Kantor? 🏢',
      body: 'Jangan lupa untuk melakukan Check-in absensi sekarang!',
      hour: _checkInHour,
      minute: _checkInMinute,
    );
  }

  Future<void> _rescheduleCheckOut() async {
    await NotificationService.scheduleNotification(
      id: 102,
      title: 'Waktunya Pulang! ⏰',
      body: 'Jangan lupa Check-out untuk mencatat jam kerja hari ini.',
      hour: _checkOutHour,
      minute: _checkOutMinute,
    );
  }

  /// Atur jam pengingat Check-in dan simpan ke local storage
  Future<void> setCheckInTime(int hour, int minute) async {
    _checkInHour = hour;
    _checkInMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('checkInHour', hour);
    await prefs.setInt('checkInMinute', minute);

    if (_checkInReminder) {
      await _rescheduleCheckIn();
      await NotificationService.showInstantNotification(
        id: 9993,
        title: 'Jadwal Diperbarui ✅',
        body: 'Pengingat Check-in diatur ke ${checkInTimeLabel}',
      );
    }
    notifyListeners();
  }

  /// Atur jam pengingat Check-out dan simpan ke local storage
  Future<void> setCheckOutTime(int hour, int minute) async {
    _checkOutHour = hour;
    _checkOutMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('checkOutHour', hour);
    await prefs.setInt('checkOutMinute', minute);

    if (_checkOutReminder) {
      await _rescheduleCheckOut();
      await NotificationService.showInstantNotification(
        id: 9994,
        title: 'Jadwal Diperbarui ✅',
        body: 'Pengingat Check-out diatur ke ${checkOutTimeLabel}',
      );
    }
    notifyListeners();
  }

  Future<void> toggleCheckIn(bool value) async {
    _checkInReminder = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('checkInReminder', value);

    if (value) {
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