import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/attendance_history_provider.dart';
import '../providers/overtime_provider.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'overtime_screen.dart';
import 'attendance_list_screen.dart';
import 'check_in_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OvertimeProvider>().loadRecords();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshGlobalData();
    }
  }

  void _refreshGlobalData() {
    final auth = context.read<AuthProvider>();
    if (auth.status == AuthStatus.authenticated) {
      // Sync datetime & status hari ini
      auth.syncDatetime();
      context.read<AttendanceProvider>().fetchAttendances(
            nik: auth.userNik,
            compCode: auth.compCode,
            token: auth.authToken,
          );
    }
  }

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
    _onTabChanged(index);
  }

  void _onTabChanged(int index) {
    final auth = context.read<AuthProvider>();
    if (auth.status != AuthStatus.authenticated) return;

    if (index == 0) {
      // Refresh Beranda
      context.read<AttendanceProvider>().fetchAttendances(
            nik: auth.userNik,
            compCode: auth.compCode,
            token: auth.authToken,
          );
    } else if (index == 1) {
      // Refresh Datetime Session & Absensi (List/History)
      auth.syncDatetime();
      final dt = auth.datetimeSession;
      context.read<AttendanceHistoryProvider>().fetchHistory(
            nik: auth.userNik,
            compCode: auth.compCode,
            periode: (dt != null && dt.periode.isNotEmpty)
                ? dt.periode
                : DateFormat('yyyy').format(DateTime.now()),
            startDate: (dt != null && dt.startDate.isNotEmpty)
                ? dt.startDate
                : DateFormat('dd-MM-yyyy').format(
                    DateTime(DateTime.now().year, DateTime.now().month, 1)),
            endDate: (dt != null && dt.endDate.isNotEmpty)
                ? dt.endDate
                : DateFormat('dd-MM-yyyy').format(DateTime.now()),
          );
    } else if (index == 2) {
      // Refresh Halaman Absensi (Fingerprint/Check-in)
      context.read<AttendanceProvider>().fetchAttendances(
            nik: auth.userNik,
            compCode: auth.compCode,
            token: auth.authToken,
          );
    }
  }

  List<Widget> get _screens => [
        HomeScreen(onNavigateToTab: _navigateToTab),
        const AttendanceListScreen(),
        const CheckInScreen(),
        const ProfileScreen(),
        const SettingsScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Beranda',
                  index: 0,
                  currentIndex: _currentIndex,
                  onTap: _navigateToTab,
                ),
                _NavItem(
                  icon: Icons.list_alt_rounded,
                  label: 'Absensi',
                  index: 1,
                  currentIndex: _currentIndex,
                  onTap: _navigateToTab,
                ),
                // Center check-in button
                GestureDetector(
                  onTap: () => _navigateToTab(2),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          AppTheme.accent
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Profil',
                  index: 3,
                  currentIndex: _currentIndex,
                  onTap: _navigateToTab,
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Setting',
                  index: 4,
                  currentIndex: _currentIndex,
                  onTap: _navigateToTab,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Function(int) onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : (isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppTheme.primary
                    : (isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
