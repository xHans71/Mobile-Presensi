import 'package:flutter/material.dart';

import '../models/attendance_history_response.dart';
import '../models/attendance_model.dart';
import '../services/attendance_service.dart';

class AttendanceHistoryProvider extends ChangeNotifier {
  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Stats
  String jmlHadir = '0';
  String jmlSakitIzin = '0';
  String jmlCuti = '0';
  String jmlDinas = '0';
  String jmlMangkir = '0';
  String jmlKoreksi = '0';

  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchHistory({
    required String nik,
    required String compCode,
    required String periode,
    required String startDate,
    required String endDate,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await AttendanceService.getAttendanceHistory(
        nik: nik,
        compCode: compCode,
        periode: periode,
        startDate: startDate,
        endDate: endDate,
      );

      if (result.success && result.data != null) {
        final data = result.data!;
        _attendances = data.list;
        jmlHadir = data.jmlHadir;
        jmlSakitIzin = data.jmlSakitIzin;
        jmlCuti = data.jmlCuti;
        jmlDinas = data.jmlDinas;
        jmlMangkir = data.jmlMangkir;
        jmlKoreksi = data.jmlKoreksi;
      } else {
        _errorMessage = result.message;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
