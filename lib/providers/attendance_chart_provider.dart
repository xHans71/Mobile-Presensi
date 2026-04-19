// lib/providers/attendance_chart_provider.dart
import 'package:flutter/material.dart';
import '../services/attendance_service.dart';

/// Data per bulan untuk bar chart tahunan
class MonthlyChartData {
  final int month; // 1-12
  final String label; // "Jan", "Feb", dst
  final int hadir;
  final int terlambat;
  final int sakitIzin;

  MonthlyChartData({
    required this.month,
    required this.label,
    required this.hadir,
    required this.terlambat,
    required this.sakitIzin,
  });

  int get total => hadir + terlambat + sakitIzin;
}

/// Data untuk pie chart periode
class PeriodChartData {
  final int hadir;
  final int terlambat;
  final int sakitIzin;
  final int cuti;
  final int dinas;
  final int mangkir;

  PeriodChartData({
    required this.hadir,
    required this.terlambat,
    required this.sakitIzin,
    required this.cuti,
    required this.dinas,
    required this.mangkir,
  });

  int get total => hadir + terlambat + sakitIzin + cuti + dinas + mangkir;
}

class AttendanceChartProvider extends ChangeNotifier {
  // Bar chart — data per bulan dalam 1 tahun
  List<MonthlyChartData> _monthlyData = [];
  bool _isLoadingBar = false;
  String _barError = '';

  // Pie chart — data periode saat ini (dari AttendanceHistoryProvider)
  PeriodChartData? _periodData;
  bool _isLoadingPie = false;
  String _pieError = '';

  // Tahun yang sedang ditampilkan
  int _selectedYear = DateTime.now().year;

  List<MonthlyChartData> get monthlyData => _monthlyData;
  PeriodChartData? get periodData => _periodData;
  bool get isLoadingBar => _isLoadingBar;
  bool get isLoadingPie => _isLoadingPie;
  String get barError => _barError;
  String get pieError => _pieError;
  int get selectedYear => _selectedYear;

  static const List<String> _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Fetch data bar chart untuk 1 tahun penuh (fetch 12 bulan sekaligus)
  Future<void> fetchYearlyData({
    required String nik,
    required String compCode,
    int? year,
  }) async {
    _selectedYear = year ?? DateTime.now().year;
    _isLoadingBar = true;
    _barError = '';
    notifyListeners();

    try {
      final String periode = _selectedYear.toString();
      final String startDate = '01-01-$_selectedYear';
      final String endDate = '31-12-$_selectedYear';

      final result = await AttendanceService.getAttendanceHistory(
        nik: nik,
        compCode: compCode,
        periode: periode,
        startDate: startDate,
        endDate: endDate,
      );

      if (result.success && result.data != null) {
        final list = result.data!.list;

        // Kelompokkan per bulan
        final Map<int, Map<String, int>> byMonth = {};
        for (int m = 1; m <= 12; m++) {
          byMonth[m] = {'hadir': 0, 'terlambat': 0, 'sakitIzin': 0};
        }

        for (final a in list) {
          final m = a.checkIn.month;
          if (byMonth.containsKey(m)) {
            final st = a.status.toLowerCase();
            if (st == 'hadir') {
              byMonth[m]!['hadir'] = (byMonth[m]!['hadir'] ?? 0) + 1;
            } else if (st == 'terlambat' || st == 'telat') {
              byMonth[m]!['terlambat'] = (byMonth[m]!['terlambat'] ?? 0) + 1;
            } else if (st == 'sakit' ||
                st == 'izin' ||
                st == 'sakit_izin' ||
                st == 'sakitizin') {
              byMonth[m]!['sakitIzin'] = (byMonth[m]!['sakitIzin'] ?? 0) + 1;
            }
          }
        }

        _monthlyData = List.generate(12, (i) {
          final m = i + 1;
          return MonthlyChartData(
            month: m,
            label: _monthLabels[i],
            hadir: byMonth[m]!['hadir']!,
            terlambat: byMonth[m]!['terlambat']!,
            sakitIzin: byMonth[m]!['sakitIzin']!,
          );
        });
      } else {
        _barError = result.message;
        _monthlyData = _emptyMonthlyData();
      }
    } catch (e) {
      _barError = e.toString();
      _monthlyData = _emptyMonthlyData();
    } finally {
      _isLoadingBar = false;
      notifyListeners();
    }
  }

  /// Update pie chart dari data AttendanceHistoryProvider (sudah di-fetch)
  void updatePeriodData({
    required int hadir,
    required int terlambat,
    required int sakitIzin,
    required int cuti,
    required int dinas,
    required int mangkir,
  }) {
    _periodData = PeriodChartData(
      hadir: hadir,
      terlambat: terlambat,
      sakitIzin: sakitIzin,
      cuti: cuti,
      dinas: dinas,
      mangkir: mangkir,
    );
    notifyListeners();
  }

  void setYear(int year) {
    if (_selectedYear != year) {
      _selectedYear = year;
      notifyListeners();
    }
  }

  List<MonthlyChartData> _emptyMonthlyData() => List.generate(
      12,
      (i) => MonthlyChartData(
            month: i + 1,
            label: _monthLabels[i],
            hadir: 0,
            terlambat: 0,
            sakitIzin: 0,
          ));
}
