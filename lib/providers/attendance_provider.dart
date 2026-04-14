import 'dart:io';
import 'dart:math';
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

  /// Inject datetime session dari luar (biasanya dari AuthProvider)
  void setDatetimeSession(DateTimeSession? session) {
    _datetimeSession = session;
    notifyListeners();
  }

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

  /// Hitung jarak antara dua titik koordinat (dalam meter) menggunakan Haversine Formula
  static double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // meter
    final double dLat = _toRad(lat2 - lat1);
    final double dLon = _toRad(lon2 - lon1);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) *
            cos(_toRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double deg) => deg * (pi / 180);

  /// Validasi apakah posisi user berada dalam radius yang diizinkan session.
  /// Return null jika lolos, return pesan error jika gagal.
  String? _validateRadius(double userLat, double userLng) {
    if (_datetimeSession == null) return null; // Tidak ada session → lewati

    final sessionLat = double.tryParse(_datetimeSession!.latitude);
    final sessionLng = double.tryParse(_datetimeSession!.longitude);
    final sessionRadius = double.tryParse(_datetimeSession!.radius);

    // Jika salah satu tidak valid, skip validasi
    if (sessionLat == null || sessionLng == null || sessionRadius == null) {
      return null;
    }

    final double distance =
        _calculateDistance(userLat, userLng, sessionLat, sessionLng);

    if (distance > sessionRadius) {
      final distanceText = distance.toStringAsFixed(0);
      final radiusText = sessionRadius.toStringAsFixed(0);
      return 'Anda berada di luar area kerja.\nJarak: ${distanceText}m | Radius izin: ${radiusText}m';
    }

    return null; // Dalam radius → lolos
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

    // Validasi radius dari datetime_session
    final radiusError = _validateRadius(lat, lng);
    if (radiusError != null) {
      _isLoading = false;
      _errorMessage = radiusError;
      notifyListeners();
      return false;
    }

    final result = await AttendanceService.submitAttendance(
      nik: nik,
      compCode: compCode,
      type: "1", // 1 for Check-in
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

    // Validasi radius dari datetime_session
    final radiusError = _validateRadius(lat, lng);
    if (radiusError != null) {
      _isLoading = false;
      _errorMessage = radiusError;
      notifyListeners();
      return false;
    }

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
