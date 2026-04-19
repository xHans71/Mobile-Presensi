// lib/screens/settings_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/home_custom_provider.dart';
import '../providers/notification_provider.dart';
import '../services/notification_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/header_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = theme.isDarkMode;
    final custom = context.watch<HomeCustomProvider>();
    final notif = context.watch<NotificationProvider>();

    final colorChoices = [
      {
        'id': 'gradient_blue',
        'label': 'Blue',
        'color': const Color(0xFF2563EB)
      },
      {'id': 'green', 'label': 'Green', 'color': const Color(0xFF10B981)},
      {'id': 'purple', 'label': 'Purple', 'color': const Color(0xFF7C3AED)},
      {'id': 'orange', 'label': 'Orange', 'color': const Color(0xFFF59E0B)},
      {'id': 'red', 'label': 'Red', 'color': const Color(0xFFEF4444)},
      {'id': 'teal', 'label': 'Teal', 'color': const Color(0xFF14B8A6)},
      {'id': 'indigo', 'label': 'Indigo', 'color': const Color(0xFF6366F1)},
      {'id': 'pink', 'label': 'Pink', 'color': const Color(0xFFEC4899)},
    ];

    final patterns = [
      {'id': 'none', 'label': 'Polos'},
      {'id': 'dots', 'label': 'Dots'},
      {'id': 'waves', 'label': 'Waves'},
      {'id': 'grid', 'label': 'Grid'},
      {'id': 'diagonal', 'label': 'Diagonal'},
      {'id': 'zigzag', 'label': 'ZigZag'},
      {'id': 'bubbles', 'label': 'Bubbles'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          // ── TAMPILAN HOME ─────────────────────────────────────────────
          _buildSectionHeader(context, 'Tampilan Beranda', Icons.home_outlined),
          const SizedBox(height: 12),
          _buildSettingsCard(context, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                'Konten Bawah',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ),
            _HomeDisplayModePicker(custom: custom, isDark: isDark),
            const SizedBox(height: 8),
          ]).animate().slideY(begin: 0.2).fadeIn(),

          const SizedBox(height: 24),

          // ─── SECTION: Tampilan & Tema ────────────────────────────────────
          _buildSectionHeader(
              context, 'Tampilan & Tema', Icons.palette_outlined),
          const SizedBox(height: 12),
          _buildSettingsCard(
            context,
            children: [
              ListTile(
                leading: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: isDark ? Colors.amber : Colors.blue),
                title: Text('Mode Gelap',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                trailing: Switch(
                  value: isDark,
                  onChanged: (val) => theme.toggleTheme(),
                ),
              ),
              const Divider(height: 1, indent: 55),
              ListTile(
                leading: const Icon(Icons.dashboard_customize_rounded,
                    color: AppTheme.accent),
                title: Text('Tampilan Beranda',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: Text(
                  custom.displayMode == HomeDisplayMode.riwayat
                      ? 'Menampilkan riwayat terbaru'
                      : 'Menampilkan grafik statistik',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12),
                ),
                trailing: DropdownButton<HomeDisplayMode>(
                  value: custom.displayMode,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                  borderRadius: BorderRadius.circular(12),
                  items: [
                    DropdownMenuItem(
                      value: HomeDisplayMode.riwayat,
                      child: Text('Riwayat',
                          style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                    ),
                    DropdownMenuItem(
                      value: HomeDisplayMode.grafik,
                      child: Text('Grafik',
                          style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) custom.setDisplayMode(val);
                  },
                ),
              ),
              const Divider(height: 1, indent: 55),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Warna Aksen (Global)',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).hintColor)),
              ),
              _buildColorPicker(context, colorChoices, custom),
              const Divider(height: 1, indent: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Pola Header Halaman',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).hintColor)),
              ),
              _buildPatternPicker(context, patterns, custom),
            ],
          ).animate().slideY(begin: 0.1).fadeIn(),

          const SizedBox(height: 32),

          // ─── SECTION: Background Gambar ──────────────────────────────────
          _buildSectionHeader(
              context, 'Background Gambar', Icons.wallpaper_rounded),
          const SizedBox(height: 12),
          _buildSettingsCard(
            context,
            children: [
              // Background Home
              _buildImagePickerTile(
                context: context,
                icon: Icons.home_rounded,
                label: 'Background Halaman Home',
                subtitle: custom.homeImagePath != null
                    ? 'Gambar kustom aktif'
                    : 'Gunakan gambar dari galeri',
                imagePath: custom.homeImagePath,
                onPick: () async {
                  final ok = await custom.pickHomeImage();
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memilih gambar',
                            style: GoogleFonts.plusJakartaSans()),
                        backgroundColor: AppTheme.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                onClear: custom.homeImagePath != null
                    ? () => custom.clearHomeImage()
                    : null,
              ),
              const Divider(height: 1, indent: 55),
              // Background Profil
              _buildImagePickerTile(
                context: context,
                icon: Icons.person_rounded,
                label: 'Background Halaman Profil',
                subtitle: custom.profileImagePath != null
                    ? 'Gambar kustom aktif'
                    : 'Gunakan gambar dari galeri',
                imagePath: custom.profileImagePath,
                onPick: () async {
                  final ok = await custom.pickProfileImage();
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memilih gambar',
                            style: GoogleFonts.plusJakartaSans()),
                        backgroundColor: AppTheme.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                onClear: custom.profileImagePath != null
                    ? () => custom.clearProfileImage()
                    : null,
              ),
            ],
          ).animate(delay: 100.ms).slideY(begin: 0.1).fadeIn(),

          const SizedBox(height: 32),

          // ─── SECTION: Notifikasi & Sistem ────────────────────────────────
          _buildSectionHeader(context, 'Notifikasi & Sistem',
              Icons.notifications_active_outlined),
          const SizedBox(height: 12),
          _buildSettingsCard(
            context,
            children: [
              // Check-in reminder + time picker
              ListTile(
                leading:
                    const Icon(Icons.login_rounded, color: AppTheme.success),
                title: Text('Pengingat Check-in',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: GestureDetector(
                  onTap: notif.checkInReminder
                      ? () => _pickTime(
                            context: context,
                            initialHour: notif.checkInHour,
                            initialMinute: notif.checkInMinute,
                            onTimePicked: (h, m) => notif.setCheckInTime(h, m),
                          )
                      : null,
                  child: Text(
                    'Pukul ${notif.checkInTimeLabel} — Ketuk untuk ubah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: notif.checkInReminder
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).hintColor,
                    ),
                  ),
                ),
                trailing: Switch(
                  value: notif.checkInReminder,
                  onChanged: (val) => notif.toggleCheckIn(val),
                ),
              ),
              const Divider(height: 1, indent: 55),
              // Check-out reminder + time picker
              ListTile(
                leading:
                    const Icon(Icons.logout_rounded, color: AppTheme.danger),
                title: Text('Pengingat Check-out',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: GestureDetector(
                  onTap: notif.checkOutReminder
                      ? () => _pickTime(
                            context: context,
                            initialHour: notif.checkOutHour,
                            initialMinute: notif.checkOutMinute,
                            onTimePicked: (h, m) => notif.setCheckOutTime(h, m),
                          )
                      : null,
                  child: Text(
                    'Pukul ${notif.checkOutTimeLabel} — Ketuk untuk ubah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: notif.checkOutReminder
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).hintColor,
                    ),
                  ),
                ),
                trailing: Switch(
                  value: notif.checkOutReminder,
                  onChanged: (val) => notif.toggleCheckOut(val),
                ),
              ),
              const Divider(height: 1, indent: 55),
              ListTile(
                leading: const Icon(Icons.battery_saver_rounded,
                    color: Colors.green),
                title: Text('Abaikan Optimasi Baterai',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: Text('Agar notifikasi lebih stabil di background',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () =>
                    NotificationService.requestIgnoreBatteryOptimization(),
              ),
            ],
          ).animate(delay: 200.ms).slideY(begin: 0.1).fadeIn(),

          const SizedBox(height: 32),

          // ─── Logout Button ────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context, auth),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                'Keluar',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.danger,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ).animate(delay: 300.ms).slideY(begin: 0.2).fadeIn(),
        ],
      ),
    );
  }

  // ─── TimePicker helper ───────────────────────────────────────────────────

  Future<void> _pickTime({
    required BuildContext context,
    required int initialHour,
    required int initialMinute,
    required void Function(int hour, int minute) onTimePicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onTimePicked(picked.hour, picked.minute);
    }
  }

  // ─── Image Picker Tile ───────────────────────────────────────────────────

  Widget _buildImagePickerTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String subtitle,
    required String? imagePath,
    required VoidCallback onPick,
    VoidCallback? onClear,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: imagePath != null && File(imagePath).existsSync()
            ? Image.file(File(imagePath),
                width: 44, height: 44, fit: BoxFit.cover)
            : Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon,
                    color: Theme.of(context).colorScheme.primary, size: 22),
              ),
      ),
      title: Text(label,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: imagePath != null
                  ? AppTheme.success
                  : Theme.of(context).hintColor)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onClear != null)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded,
                  color: AppTheme.danger, size: 20),
              tooltip: 'Hapus gambar',
              onPressed: onClear,
            ),
          IconButton(
            icon: Icon(Icons.image_search_rounded,
                color: Theme.of(context).colorScheme.primary, size: 22),
            tooltip: 'Pilih dari galeri',
            onPressed: onPick,
          ),
        ],
      ),
    );
  }

  // ─── Section Header ──────────────────────────────────────────────────────

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(BuildContext context,
      {required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildColorPicker(BuildContext context,
      List<Map<String, Object>> colorChoices, HomeCustomProvider custom) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: colorChoices.map((item) {
            final isSelected = custom.bgColor == item['id'];
            final color = item['color'] as Color;

            return GestureDetector(
              onTap: () => custom.setBgColor(item['id'] as String),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  border: isSelected
                      ? Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 3)
                      : Border.all(color: Colors.black.withOpacity(0.1)),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Keluar',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(
                color: AppTheme.lightTextSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (_) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Keluar',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternPicker(BuildContext context,
      List<Map<String, String>> patterns, HomeCustomProvider custom) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: patterns.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = patterns[index];
          final isSelected = custom.bgPattern == item['id'];

          return GestureDetector(
            onTap: () => custom.setBgPattern(item['id'] as String),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF1E293B),
                    border: isSelected
                        ? Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2.5)
                        : Border.all(color: Colors.black.withOpacity(0.1)),
                  ),
                  child: Stack(
                    children: [
                      if (item['id'] == 'none')
                        const Center(
                            child: Icon(Icons.block_flipped,
                                color: Colors.white24, size: 20))
                      else
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: HeaderBackground(
                              bgColorId: custom.bgColor,
                              bgPatternId: item['id'] as String,
                            ),
                          ),
                        ),
                      if (isSelected)
                        Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary,
                                size: 14),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['label'] as String,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME DISPLAY MODE PICKER
// ─────────────────────────────────────────────────────────────────────────────

class _HomeDisplayModePicker extends StatelessWidget {
  final HomeCustomProvider custom;
  final bool isDark;

  const _HomeDisplayModePicker({
    required this.custom,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _ModeOption(
            icon: Icons.list_alt_rounded,
            label: 'Riwayat',
            subtitle: 'Daftar absensi terbaru',
            isSelected: custom.showRiwayat,
            isDark: isDark,
            onTap: () => custom.setDisplayMode(HomeDisplayMode.riwayat),
          ),
          const SizedBox(width: 12),
          _ModeOption(
            icon: Icons.bar_chart_rounded,
            label: 'Grafik',
            subtitle: 'Bar & Pie chart',
            isSelected: custom.showGrafik,
            isDark: isDark,
            onTap: () => custom.setDisplayMode(HomeDisplayMode.grafik),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _ModeOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected
                ? primary.withOpacity(0.08)
                : (isDark ? AppTheme.darkBg : AppTheme.lightBg),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? primary
                  : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected
                        ? primary
                        : (isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          size: 10, color: Colors.white),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? primary
                      : (isDark ? AppTheme.darkText : AppTheme.lightText),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
