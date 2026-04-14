// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/home_custom_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/header_background.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.userNik.isNotEmpty) {
        context.read<ProfileProvider>().fetchProfile(auth.userNik);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final auth = context.watch<AuthProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final custom = context.watch<HomeCustomProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final profile = profileProvider.profile;

    final hadir =
        attendance.attendances.where((a) => a.status == 'hadir').length;
    final terlambat = attendance.attendances
        .where((a) => a.status == 'terlambat' || a.status == 'telat')
        .length;
    final izin = attendance.attendances.where((a) => a.status == 'izin').length;
    final sakit =
        attendance.attendances.where((a) => a.status == 'sakit').length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Elegant Header with Profile Info
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: Theme.of(context).primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  HeaderBackground(
                    bgColorId: custom.bgColor,
                    bgPatternId: custom.bgPattern,
                    imagePath: custom.profileImagePath,
                  ),
                  // Gradient Overlay for readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.1),
                          Colors.black.withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),
                  // Profile Details
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Avatar with glow
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              spreadRadius: 5,
                            )
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          backgroundImage: (profile?.urlProfileDownload ??
                                      auth.userFoto)
                                  .isNotEmpty
                              ? NetworkImage(
                                  profile?.urlProfileDownload ?? auth.userFoto)
                              : null,
                          child: (profile?.urlProfileDownload ?? auth.userFoto)
                                  .isEmpty
                              ? const Icon(Icons.person_rounded,
                                  size: 50, color: Colors.white)
                              : null,
                        ),
                      )
                          .animate()
                          .scale(curve: Curves.elasticOut, duration: 800.ms),

                      const SizedBox(height: 16),
                      Text(
                        profile?.nama ??
                            (auth.userName.isNotEmpty
                                ? auth.userName
                                : 'Pengguna'),
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

                      const SizedBox(height: 4),
                      Text(
                        auth.userNik.isNotEmpty
                            ? "NIK: ${auth.userNik}"
                            : 'Unknown NIK',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ).animate(delay: 300.ms).fadeIn(),

                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Text(
                          profile?.bag ??
                              (auth.compCode.isNotEmpty
                                  ? auth.compCode
                                  : 'Corporate'),
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ).animate(delay: 400.ms).fadeIn().scale(),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Main Content
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Attendance Statistics
                _AttendanceStats(
                  hadir: hadir,
                  terlambat: terlambat,
                  izin: izin,
                  sakit: sakit,
                ).animate(delay: 400.ms).slideY(begin: 0.2).fadeIn(),

                const SizedBox(height: 32),

                // Account Information
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Informasi Akun',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppTheme.darkText : AppTheme.lightText,
                      ),
                    ),
                    Icon(Icons.info_outline_rounded,
                        size: 20,
                        color: isDark
                            ? AppTheme.darkText
                            : Theme.of(context).hintColor),
                  ],
                ),
                const SizedBox(height: 12),
                if (profileProvider.isLoading)
                  const Center(
                      child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ))
                else if (profile != null)
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.business_rounded,
                          label: 'Perusahaan',
                          value: profile.compName,
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.account_tree_rounded,
                          label: 'Departement',
                          value: profile.dept,
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.work_outline_rounded,
                          label: 'Posisi/Jabatan',
                          value: profile.bag,
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Tanggal Bergabung',
                          value: profile.tglMskComp,
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.email_outlined,
                          label: 'Alamat Email',
                          value: profile.emailAddr.isNotEmpty
                              ? profile.emailAddr
                              : '-',
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.phone_android_rounded,
                          label: 'Nomor WhatsApp',
                          value: profile.hp1.isNotEmpty ? profile.hp1 : '-',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ).animate(delay: 500.ms).fadeIn()
                else
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.badge_outlined,
                          label: 'NIK Pegawai',
                          value: auth.userNik,
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.phone_android_rounded,
                          label: 'Nomor WhatsApp',
                          value:
                              auth.userPhone.isNotEmpty ? auth.userPhone : '-',
                          isDark: isDark,
                        ),
                        _Divider(isDark: isDark),
                        _InfoRow(
                          icon: Icons.business_center_outlined,
                          label: 'Kode Instansi',
                          value: auth.compCode,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ).animate(delay: 500.ms).fadeIn(),

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon,
                size: 18,
                color: isDark
                    ? AppTheme.darkText
                    : Theme.of(context).primaryColor),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 60,
      endIndent: 16,
      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
    );
  }
}

class _AttendanceStats extends StatelessWidget {
  final int hadir;
  final int terlambat;
  final int izin;
  final int sakit;

  const _AttendanceStats({
    required this.hadir,
    required this.terlambat,
    required this.izin,
    required this.sakit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   'Statistik Absensi',
        //   style: GoogleFonts.plusJakartaSans(
        //     fontSize: 16,
        //     fontWeight: FontWeight.w700,
        //   ),
        // ),
        // const SizedBox(height: 12),
        // Row(
        //   children: [
        //     Expanded(
        //       child: _StatCard(
        //         label: 'Hadir',
        //         value: hadir.toString(),
        //         color: Theme.of(context).colorScheme.primary,
        //         icon: Icons.check_circle_outline_rounded,
        //         isDark: Theme.of(context).brightness == Brightness.dark,
        //       ),
        //     ),
        //     const SizedBox(width: 12),
        //     Expanded(
        //       child: _StatCard(
        //         label: 'Terlambat',
        //         value: terlambat.toString(),
        //         color: Theme.of(context).colorScheme.secondary,
        //         icon: Icons.access_time_rounded,
        //         isDark: Theme.of(context).brightness == Brightness.dark,
        //       ),
        //     ),
        //   ],
        // ),
        // const SizedBox(height: 12),
        // Row(
        //   children: [
        //     Expanded(
        //       child: _StatCard(
        //         label: 'Izin',
        //         value: izin.toString(),
        //         color: Theme.of(context).colorScheme.tertiary,
        //         icon: Icons.assignment_outlined,
        //         isDark: Theme.of(context).brightness == Brightness.dark,
        //       ),
        //     ),
        //     const SizedBox(width: 12),
        //     Expanded(
        //       child: _StatCard(
        //         label: 'Sakit',
        //         value: sakit.toString(),
        //         color: Theme.of(context).colorScheme.error,
        //         icon: Icons.medical_services_outlined,
        //         isDark: Theme.of(context).brightness == Brightness.dark,
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }
}
