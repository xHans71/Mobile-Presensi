// lib/screens/overtime_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/overtime_model.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/overtime_provider.dart';
import '../theme/app_theme.dart';
import '../services/overtime_export_service.dart';
import 'overtime_detail_screen.dart';

class OvertimeScreen extends StatefulWidget {
  const OvertimeScreen({super.key});

  @override
  State<OvertimeScreen> createState() => _OvertimeScreenState();
}

class _OvertimeScreenState extends State<OvertimeScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDarkMode;
    final overtime = context.watch<OvertimeProvider>();
    final auth = context.watch<AuthProvider>();

    final groupedRecords = overtime.getRecordsByDate(_selectedMonth, _selectedYear);
    final sortedKeys = groupedRecords.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Lembur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: () => _showExportSheet(context, overtime, auth),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCards(overtime),
          Expanded(
            child: sortedKeys.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: sortedKeys.length,
                    itemBuilder: (context, index) {
                      final dateKey = sortedKeys[index];
                      final records = groupedRecords[dateKey]!;
                      DateTime date;
                      try {
                        date = DateTime.parse(dateKey);
                      } catch (e) {
                         // Fallback jika format kuncinya aneh
                        date = records.isNotEmpty ? records.first.date : DateTime.now();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                              ),
                            ),
                          ),
                          ...records.map((r) => _OvertimeCard(record: r)),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOvertimeSheet(context),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildSummaryCards(OvertimeProvider provider) {
    final monthDuration = provider.getTotalDuration(_selectedMonth, _selectedYear);
    final monthCount = provider.getTotalCount(_selectedMonth, _selectedYear);
    final allTimeDuration = provider.totalDurationAllTime;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primary.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _SummaryItem(
                  label: 'Bulan Ini',
                  value: '$monthCount Sesi',
                  icon: Icons.calendar_month_rounded,
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _SummaryItem(
                  label: 'Durasi ($monthCount)',
                  value: _formatDurationShort(monthDuration),
                  icon: Icons.timer_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Seluruh Waktu',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  _formatDurationShort(allTimeDuration),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: -0.1).fadeIn();
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off_rounded, 
               size: 80, 
               color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          const SizedBox(height: 16),
          Text(
            'Belum ada catatan lembur',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  String _formatDurationShort(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}j ${m}m';
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Sesuai Periode', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedMonth,
                      decoration: const InputDecoration(labelText: 'Bulan'),
                      items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(DateFormat('MMMM', 'id_ID').format(DateTime(2024, i + 1))))),
                      onChanged: (val) => setSheetState(() => _selectedMonth = val!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedYear,
                      decoration: const InputDecoration(labelText: 'Tahun'),
                      items: List.generate(3, (i) => DropdownMenuItem(value: DateTime.now().year - i, child: Text((DateTime.now().year - i).toString()))),
                      onChanged: (val) => setSheetState(() => _selectedYear = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime.now().month;
                          _selectedYear = DateTime.now().year;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Reset Filter'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportSheet(BuildContext context, OvertimeProvider overtime, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Export Catatan Lembur', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.description_rounded, color: Colors.green),
              title: const Text('Format CSV (Excel)'),
              onTap: () {
                Navigator.pop(ctx);
                final records = overtime.records.where((r) => r.date.month == _selectedMonth && r.date.year == _selectedYear).toList();
                OvertimeExportService.exportToCSV(records, 'Lembur_${auth.userNik}_${_selectedMonth}_$_selectedYear');
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
              title: const Text('Format PDF (Siap Cetak)'),
              onTap: () {
                Navigator.pop(ctx);
                final records = overtime.records.where((r) => r.date.month == _selectedMonth && r.date.year == _selectedYear).toList();
                OvertimeExportService.exportToPDF(
                  records: records,
                  userName: auth.userName,
                  userNik: auth.userNik,
                  period: '${DateFormat('MMMM', 'id_ID').format(DateTime(2000, _selectedMonth))} $_selectedYear',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOvertimeSheet(BuildContext context) {
    final titleController = TextEditingController();
    final noteController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catat Lembur Baru', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(
              controller: titleController,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Judul Lembur', hintText: 'misal: Maintenance Serper'),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal'),
              subtitle: Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(selectedDate)),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) selectedDate = picked;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)', hintText: 'Deskripsi singkat pekerjaan...'),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleManualAdd(context, titleController.text, selectedDate, noteController.text),
                    child: const Text('Catat Manual'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isEmpty) return;
                      final record = OvertimeRecord(
                        id: OvertimeRecord.generateId(),
                        title: titleController.text,
                        date: selectedDate,
                        status: OvertimeStatus.berjalan,
                        notes: noteController.text.isEmpty ? null : noteController.text,
                        sessions: [
                          OvertimeSession(
                              id: OvertimeRecord.generateId(),
                              startTime: DateTime.now())
                        ],
                      );
                      context.read<OvertimeProvider>().addRecord(record);
                      Navigator.pop(context);
                    },
                    child: const Text('Mulai Sekarang'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleManualAdd(BuildContext context, String title, DateTime date, String note) async {
    if (title.isEmpty) return;
    
    final start = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (start == null) return;
    
    // ignore: use_build_context_synchronously
    final end = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (end == null) return;

    final startDt = DateTime(date.year, date.month, date.day, start.hour, start.minute);
    var endDt = DateTime(date.year, date.month, date.day, end.hour, end.minute);
    
    if (endDt.isBefore(startDt)) {
      endDt = endDt.add(const Duration(days: 1));
    }

    final record = OvertimeRecord(
      id: OvertimeRecord.generateId(),
      title: title,
      date: date,
      status: OvertimeStatus.selesai,
      notes: note.isEmpty ? null : note,
      sessions: [
        OvertimeSession(
            id: OvertimeRecord.generateId(), startTime: startDt, endTime: endDt),
      ],
    );

    // ignore: use_build_context_synchronously
    context.read<OvertimeProvider>().addRecord(record);
    // ignore: use_build_context_synchronously
    Navigator.pop(context);
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: Colors.white70),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
          Text(value, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _OvertimeCard extends StatelessWidget {
  final OvertimeRecord record;

  const _OvertimeCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeFormat = DateFormat('HH:mm');

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OvertimeDetailScreen(recordId: record.id))),
      onLongPress: () => _showDeleteConfirm(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          record.title,
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(status: record.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 14, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${record.jamMulai != null ? timeFormat.format(record.jamMulai!) : '-'} → ${record.jamSelesai != null ? timeFormat.format(record.jamSelesai!) : '-'}',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12),
                      ),
                      if (record.jamMulai != null && record.jamSelesai != null && 
                          record.jamSelesai!.day != record.jamMulai!.day) ...[
                        const SizedBox(width: 4),
                        Text(
                          '(+1)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.danger,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        _formatDuration(record.totalDuration),
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ],
        ),
      ),
    ).animate().slideX(begin: 0.1).fadeIn();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}j ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text('Data lembur ini akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              context.read<OvertimeProvider>().deleteRecord(record.id);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final OvertimeStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    bool animate = false;

    switch (status) {
      case OvertimeStatus.berjalan:
        color = AppTheme.primary;
        label = 'Berjalan';
        animate = true;
        break;
      case OvertimeStatus.dijeda:
        color = AppTheme.warning;
        label = 'Dijeda';
        break;
      case OvertimeStatus.selesai:
        color = AppTheme.success;
        label = 'Selesai';
        break;
      default:
        color = Colors.grey;
        label = 'Baru';
    }

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: GoogleFonts.plusJakartaSans(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );

    if (animate) {
      return chip.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 1, end: 1.05, duration: 800.ms);
    }
    return chip;
  }
}
