import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/attendance_model.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/home_custom_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/header_background.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int)? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<AttendanceProvider>().fetchAttendances(
            nik: auth.userNik,
            compCode: auth.compCode,
            token: auth.authToken,
          );
    });

    // Start timer once to update UI every minute
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String calculateDuration(String? startTime, String? endTime) {
    if (startTime == null || startTime.isEmpty) {
      return "-";
    }

    try {
      List<String> startParts = startTime.split(':');
      int startTotalMinutes =
          (int.parse(startParts[0]) * 60) + int.parse(startParts[1]);

      int endTotalMinutes;

      if (endTime == null || endTime.isEmpty || endTime == "-") {
        DateTime now = DateTime.now();
        endTotalMinutes = (now.hour * 60) + now.minute;
      } else {
        List<String> endParts = endTime.split(':');
        endTotalMinutes =
            (int.parse(endParts[0]) * 60) + int.parse(endParts[1]);
      }

      int diffMinutes = endTotalMinutes - startTotalMinutes;
      if (diffMinutes < 0) return "0j 0m";

      int hours = diffMinutes ~/ 60;
      int minutes = diffMinutes % 60;

      return "${hours}j ${minutes}m";
    } catch (e) {
      return "-";
    }
  }

  void _goToSettings() {
    Navigator.pushNamed(context, '/settings');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final auth = context.watch<AuthProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final custom = context.watch<HomeCustomProvider>();
    final now = DateTime.now();

    final rawIn = attendance.todayAttendance?.checkIn;
    final rawOut = attendance.todayAttendance?.checkOut;

    final String? jamMasuk =
        rawIn != null ? DateFormat('HH:mm').format(rawIn) : null;
    final String? jamKeluar =
        rawOut != null ? DateFormat('HH:mm').format(rawOut) : null;

    final durationText = calculateDuration(jamMasuk, jamKeluar);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            // actions: [
            //   IconButton(
            //     onPressed: _goToSettings,
            //     icon: const Icon(Icons.settings_rounded, color: Colors.white),
            //   ),
            //   const SizedBox(width: 8),
            // ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  HeaderBackground(
                    bgColorId: custom.bgColor,
                    bgPatternId: custom.bgPattern,
                    imagePath: custom.homeImagePath,
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selamat ${_getGreeting()},',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      auth.userName.isNotEmpty
                                          ? auth.userName
                                          : 'Pengguna',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                                .format(now),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Today's attendance card
                _TodayCard(
                  todayAttendance: attendance.todayAttendance,
                  durationText: durationText,
                ).animate().slideY(begin: 0.2).fadeIn(),

                const SizedBox(height: 20),

                // Stats row
                _StatsRow(
                  hadir: attendance.todayAttendance?.jmlHadir ?? '0',
                  telat: attendance.todayAttendance?.jmlTelat ?? '0',
                ).animate(delay: 100.ms).slideY(begin: 0.2).fadeIn(),

                const SizedBox(height: 24),

                // Recent attendance
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Riwayat Terbaru',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppTheme.darkText : AppTheme.lightText,
                      ),
                    ),
                    TextButton(
                      onPressed: () => widget.onNavigateToTab?.call(1),
                      child: Text(
                        'Lihat semua',
                        style: GoogleFonts.plusJakartaSans(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ).animate(delay: 150.ms).fadeIn(),

                const SizedBox(height: 8),

                if (attendance.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  ...attendance.attendances
                      .take(5)
                      .toList()
                      .asMap()
                      .entries
                      .map(
                        (entry) => _AttendanceItem(
                          attendance: entry.value,
                        )
                            .animate(
                                delay: Duration(
                                    milliseconds: 200 + entry.key * 80))
                            .slideX(begin: 0.2)
                            .fadeIn(),
                      ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Pagi';
    if (hour < 15) return 'Siang';
    if (hour < 18) return 'Sore';
    return 'Malam';
  }
}

class _TodayCard extends StatelessWidget {
  final AttendanceModel? todayAttendance;
  final String durationText;

  const _TodayCard({
    this.todayAttendance,
    required this.durationText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final bool hasCheckedIn = todayAttendance != null;
    final bool hasCheckedOut = todayAttendance?.isCheckedOut ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Hari Ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const Spacer(),
              if (hasCheckedIn) _StatusBadge(status: todayAttendance!.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _TimeCard(
                label: 'Check In',
                time: hasCheckedIn
                    ? DateFormat('HH:mm').format(todayAttendance!.checkIn)
                    : '--:--',
                icon: Icons.login_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Container(
                width: 1,
                height: 50,
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
              const SizedBox(width: 12),
              _TimeCard(
                label: 'Check Out',
                time: hasCheckedOut
                    ? DateFormat('HH:mm').format(todayAttendance!.checkOut!)
                    : '--:--',
                icon: Icons.logout_rounded,
                color: AppTheme.danger,
              ),
              const Spacer(),
              if (hasCheckedIn)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Durasi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                    Text(
                      durationText,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;

  const _TimeCard({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final String hadir;
  final String telat;

  const _StatsRow({
    required this.hadir,
    required this.telat,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Hadir',
            value: hadir,
            color: AppTheme.accent,
            icon: Icons.check_circle_outline_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Terlambat',
            value: telat,
            color: AppTheme.warning,
            icon: Icons.access_time_rounded,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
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

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case 'hadir':
        color = AppTheme.success;
        label = 'Hadir';
        break;
      case 'terlambat':
        color = AppTheme.warning;
        label = 'Terlambat';
        break;
      case 'telat':
        color = Theme.of(context).colorScheme.secondary;
        label = 'Terlambat';
        break;
      case 'izin':
        color = Theme.of(context).colorScheme.primary;
        label = 'Izin';
        break;
      case 'sakit':
        color = Theme.of(context).colorScheme.error;
        label = 'Sakit';
        break;
      default:
        color = Theme.of(context).hintColor;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _AttendanceItem extends StatelessWidget {
  final AttendanceModel attendance;

  const _AttendanceItem({required this.attendance});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _statusColor(context, attendance.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.fingerprint_rounded,
              color: _statusColor(context, attendance.status),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMM yyyy', 'id_ID')
                      .format(attendance.checkIn),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('HH:mm').format(attendance.checkIn)} - '
                  '${attendance.isCheckedOut ? DateFormat('HH:mm').format(attendance.checkOut!) : 'Belum checkout'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          _StatusBadge(status: attendance.status),
        ],
      ),
    );
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'hadir':
        return AppTheme.success;
      case 'terlambat':
        return AppTheme.warning;
      case 'telat':
        return AppTheme.warning;
      case 'izin':
        return Theme.of(context).colorScheme.primary;
      case 'sakit':
        return AppTheme.danger;
      default:
        return Theme.of(context).hintColor;
    }
  }
}
