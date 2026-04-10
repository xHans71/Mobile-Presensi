import 'dart:io';
import 'package:flutter/material.dart';
import '../models/api_response.dart';
import '../models/attendance_model.dart';
import '../services/attendance_service.dart';
import '../models/datetime_session.dart';

class AttendanceProvider extends ChangeNotifier {
  List<AttendanceModel> _attendances = [];
  AttendanceModel? _todayAttendance;
  DateTimeSession? _datetimeSession;
  bool _isLoading = false;
  String _errorMessage = '';

  List<AttendanceModel> get attendances => _attendances;
  AttendanceModel? get todayAttendance => _todayAttendance;
  DateTimeSession? get datetimeSession => _datetimeSession;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  List<AttendanceModel> filterByDate(DateTime start, DateTime end) {
    return _attendances.where((a) {
      return a.checkIn.isAfter(start.subtract(const Duration(days: 1))) &&
          a.checkIn.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Future<void> fetchAttendances({
    required String nik,
    required String compCode,
    required String token,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    // Fetch Today AND Dashboard History concurrently
    final results = await Future.wait([
      AttendanceService.getTodayAttendance(
          nik: nik, compCode: compCode, token: token),
      AttendanceService.getAttedanceRiwayat(
          nik: nik,
          compCode: compCode,
          token: token), // Dashboard Riwayat (Recent)
    ]);

    final todayResult = results[0] as ApiResponse<AttendanceModel?>;
    final historyResult = results[1] as ApiResponse<List<AttendanceModel>>;

    if (todayResult.success) {
      final now = DateTime.now();
      final data = todayResult.data;
      // RESET LOGIC: Cek apakah data absen memang untuk hari ini
      if (data != null &&
          data.checkIn.day == now.day &&
          data.checkIn.month == now.month &&
          data.checkIn.year == now.year) {
        _todayAttendance = data;
      } else {
        _todayAttendance = null; // Bukan hari ini, reset session
      }
    } else {
      _errorMessage = todayResult.message;
    }

    if (historyResult.success) {
      _attendances = historyResult.data ?? [];
    } else {
      if (_errorMessage.isEmpty) _errorMessage = historyResult.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkIn({
    required String nik,
    required String compCode,
    required double lat,
    required double lng,
    required String locationName,
    File? image,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await AttendanceService.submitAttendance(
      nik: nik,
      compCode: compCode,
      type: "1", // 1 for Check-in
      lat: lat,
      lng: lng,
      lokasi: locationName,
      device: "Mobile App", // Bisa didapatkan dari PackageInfo/DeviceInfo
      foto: image,
    );

    _isLoading = false;
    if (result.success) {
      // Refresh data setelah berhasil
      // fetchAttendances(nik: nik, compCode: compCode, token: token);
      // Note: better fetch externally or pass token here
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkOut({
    required String nik,
    required String compCode,
    required double lat,
    required double lng,
    required String locationName,
    File? image,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await AttendanceService.submitAttendance(
      nik: nik,
      compCode: compCode,
      type: "2", // 2 for Check-out
      lat: lat,
      lng: lng,
      lokasi: locationName,
      device: "Mobile App",
      foto: image,
    );

    _isLoading = false;
    if (result.success) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.message;
      notifyListeners();
      return false;
    }
  }
}
