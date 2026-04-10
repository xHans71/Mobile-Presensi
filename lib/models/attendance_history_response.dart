// lib/models/attendance_history_response.dart
import 'attendance_model.dart';

class AttendanceHistoryResponse {
  final String startDate;
  final String endDate;
  final String jmlHadir;
  final String jmlSakitIzin;
  final String jmlCuti;
  final String jmlDinas;
  final String jmlMangkir;
  final String jmlKoreksi;
  final List<AttendanceModel> list;

  AttendanceHistoryResponse({
    required this.startDate,
    required this.endDate,
    required this.jmlHadir,
    required this.jmlSakitIzin,
    required this.jmlCuti,
    required this.jmlDinas,
    required this.jmlMangkir,
    required this.jmlKoreksi,
    required this.list,
  });

  factory AttendanceHistoryResponse.fromJson(Map<String, dynamic> json) {
    final listData = json['data'] as List? ?? [];
    return AttendanceHistoryResponse(
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      jmlHadir: json['jml_hadir']?.toString() ?? '0',
      jmlSakitIzin: json['jml_sakit_izin']?.toString() ?? '0',
      jmlCuti: json['jml_cuti']?.toString() ?? '0',
      jmlDinas: json['jml_dinas']?.toString() ?? '0',
      jmlMangkir: json['jml_mangkir']?.toString() ?? '0',
      jmlKoreksi: json['jml_koreksi']?.toString() ?? '0',
      list: listData.map((d) => AttendanceModel.fromJson(d)).toList(),
    );
  }
}
