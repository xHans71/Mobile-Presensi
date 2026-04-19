// lib/services/overtime_export_service.dart
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/overtime_model.dart';

class OvertimeExportService {
  static Future<void> exportToCSV(List<OvertimeRecord> records, String filename) async {
    String csv = 'Tanggal,Judul,Jam Mulai,Jam Selesai,Total Durasi (Menit),Status,Catatan\n';
    final dateFormat = DateFormat('yyyy-MM-dd');
    final timeFormat = DateFormat('HH:mm');

    for (var r in records) {
      final tMulai = r.jamMulai != null ? timeFormat.format(r.jamMulai!) : '-';
      final tSelesai = r.jamSelesai != null ? timeFormat.format(r.jamSelesai!) : '-';
      final duration = r.totalDuration.inMinutes;
      
      csv += '${dateFormat.format(r.date)},"${r.title}",$tMulai,$tSelesai,$duration,${r.status.name},"${r.notes ?? ''}"\n';
    }

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$filename.csv');
    await file.writeAsString(csv);
    
    await Share.shareXFiles([XFile(file.path)], text: 'Export Catatan Lembur');
  }

  static Future<void> exportToPDF({
    required List<OvertimeRecord> records,
    required String userName,
    required String userNik,
    required String period,
  }) async {
    final pdf = pw.Document();
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('CATATAN LEMBUR', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
                    pw.Text('$userName ($userNik)'),
                  ],
                ),
                pw.Text('Periode: $period', style: pw.TextStyle(fontSize: 12)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['No', 'Tanggal', 'Judul', 'Mulai', 'Selesai', 'Durasi', 'Catatan'],
            data: List.generate(records.length, (index) {
              final r = records[index];
              return [
                index + 1,
                dateFormat.format(r.date),
                r.title,
                r.jamMulai != null ? timeFormat.format(r.jamMulai!) : '-',
                r.jamSelesai != null ? timeFormat.format(r.jamSelesai!) : '-',
                _formatDuration(r.totalDuration),
                r.notes ?? '-',
              ];
            }),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          ),
          pw.Footer(
            trailing: pw.Text('Digenerate pada ${DateFormat('d MMMM yyyy HH:mm', 'id_ID').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 8)),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  static String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}j ${m}m';
    return '${m}m';
  }
}
