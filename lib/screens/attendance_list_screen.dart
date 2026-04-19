// lib/screens/attendance_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/attendance_model.dart';
import '../providers/theme_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/attendance_history_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class AttendanceListScreen extends StatefulWidget {
  const AttendanceListScreen({super.key});

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  DateTime _startDate =
      DateTime(DateTime.now().year, DateTime.now().month, 1); // Awal bulan
  DateTime _endDate = DateTime.now();
  String _selectedFilter = 'Semua';

  final List<String> _filters = ['Semua', 'Hadir', 'Terlambat'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final dt = auth.datetimeSession;

      DateTime start = _startDate;
      DateTime end = _endDate;

      // Gunakan tanggal dari session dashboard jika ada
      if (dt != null && dt.startDate.isNotEmpty && dt.endDate.isNotEmpty) {
        try {
          final format = DateFormat('dd-MM-yyyy');
          start = format.parse(dt.startDate);
          end = format.parse(dt.endDate);

          setState(() {
            _startDate = start;
            _endDate = end;
          });
        } catch (e) {
          debugPrint("Error parsing session dates: $e");
        }
      }

      // Panggil API dengan periode (tahun) dan range tanggal yang sudah disesuaikan
      context.read<AttendanceHistoryProvider>().fetchHistory(
            nik: auth.userNik,
            compCode: auth.compCode,
            periode: (dt != null && dt.periode.isNotEmpty)
                ? dt.periode
                : DateFormat('yyyy').format(start),
            startDate: DateFormat('dd-MM-yyyy').format(start),
            endDate: DateFormat('dd-MM-yyyy').format(end),
          );
    });
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: isStart
          ? DateTime(2020)
          : _startDate, // Batasi tgl akhir min dari tgl mulai
      lastDate: isStart
          ? _endDate
          : DateTime.now(), // Batasi tgl mulai max dari tgl akhir
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) _endDate = _startDate;
        } else {
          _endDate = picked;
          if (_startDate.isAfter(_endDate)) _startDate = _endDate;
        }
      });

      // Auto-fetch data after filter changed
      if (mounted) {
        final auth = context.read<AuthProvider>();
        final dt = auth.datetimeSession;
        context.read<AttendanceHistoryProvider>().fetchHistory(
              nik: auth.userNik,
              compCode: auth.compCode,
              periode: DateFormat('yyyy').format(_startDate),
              startDate: DateFormat('dd-MM-yyyy').format(_startDate),
              endDate: DateFormat('dd-MM-yyyy').format(_endDate),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final historyProvider = context.watch<AttendanceHistoryProvider>();
    var filtered = historyProvider.attendances;

    if (_selectedFilter != 'Semua') {
      filtered = filtered
          .where((a) => a.status == _selectedFilter.toLowerCase())
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () => Navigator.pushNamed(context, '/overtime'),
          child: const Text('Daftar Absensi'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter section
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            child: Column(
              children: [
                // Date range row
                Row(
                  children: [
                    Expanded(
                      child: _DateButton(
                        label: 'Dari',
                        date: _startDate,
                        onTap: () => _pickDate(true),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                    Expanded(
                      child: _DateButton(
                        label: 'Sampai',
                        date: _endDate,
                        onTap: () => _pickDate(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Status filter chips
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final isSelected = _filters[i] == _selectedFilter;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFilter = _filters[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : (isDark
                                    ? AppTheme.darkCard
                                    : AppTheme.lightBg),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : (isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                            ),
                          ),
                          child: Text(
                            _filters[i],
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : (isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.lightTextSecondary),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Summary chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${filtered.length} data ditemukan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),
                const Spacer(),
                // _MiniStat(
                //   label: 'H',
                //   count: int.tryParse(historyProvider.jmlHadir) ?? 0,
                //   color: AppTheme.success,
                // ),
                // const SizedBox(width: 6),
                // _MiniStat(
                //   label: 'T',
                //   count: int.tryParse(historyProvider.jmlSakitIzin) ?? 0,
                //   color: AppTheme.warning,
                // ),
                // const SizedBox(width: 6),
                // _MiniStat(
                //   label: 'C',
                //   count: int.tryParse(historyProvider.jmlCuti) ?? 0,
                //   color: AppTheme.primary,
                // ),
              ],
            ),
          ),

          // List
          Expanded(
            child: historyProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _AttendanceCard(
                          attendance: filtered[i],
                        )
                            .animate(delay: Duration(milliseconds: i * 60))
                            .slideX(begin: 0.1)
                            .fadeIn(),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 14, color: AppTheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                  ),
                  Text(
                    DateFormat('d MMM yyyy').format(date),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $count',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceModel attendance;

  const _AttendanceCard({required this.attendance});

  Color get _statusColor {
    switch (attendance.status) {
      case 'hadir':
        return AppTheme.success;
      case 'telat' || 'terlambat':
        return AppTheme.warning;
      case 'izin':
        return AppTheme.primary;
      case 'sakit':
        return AppTheme.danger;
      default:
        return AppTheme.lightTextSecondary;
    }
  }

  String get _statusLabel {
    switch (attendance.status) {
      case 'hadir':
        return 'Hadir';
      case 'telat' || 'terlambat':
        return 'Terlambat';
      case 'izin':
        return 'Izin';
      case 'sakit':
        return 'Sakit';
      default:
        return attendance.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('d').format(attendance.checkIn),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _statusColor,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(attendance.checkIn),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: _statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE', 'id_ID').format(attendance.checkIn),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? AppTheme.darkText : AppTheme.lightText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          _TimeChip(
                            label:
                                DateFormat('HH:mm').format(attendance.checkIn),
                            color: AppTheme.success,
                            icon: Icons.login_rounded,
                          ),
                          const SizedBox(width: 6),
                          _TimeChip(
                            label: attendance.isCheckedOut
                                ? DateFormat('HH:mm')
                                    .format(attendance.checkOut!)
                                : '-',
                            color: attendance.isCheckedOut
                                ? AppTheme.danger
                                : AppTheme.lightTextSecondary,
                            icon: Icons.logout_rounded,
                          ),
                          if (attendance.workDuration != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              attendance.workDurationFormatted,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    _statusLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Location info
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.02)
                  : Colors.black.withOpacity(0.02),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 13,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    attendance.locationName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _TimeChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 10, color: color),
        const SizedBox(width: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data absensi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ubah filter tanggal untuk melihat data',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
