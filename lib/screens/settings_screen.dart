// lib/screens/settings_screen.dart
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
          ),

          const SizedBox(height: 32),
          _buildSectionHeader(context, 'Notifikasi & Sistem',
              Icons.notifications_active_outlined),
          const SizedBox(height: 12),
          _buildSettingsCard(
            context,
            children: [
              ListTile(
                leading:
                    const Icon(Icons.login_rounded, color: AppTheme.success),
                title: Text('Pengingat Check-in',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: Text('Pukul 08:00 WIB',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                trailing: Switch(
                  value: notif.checkInReminder,
                  onChanged: (val) => notif.toggleCheckIn(val),
                ),
              ),
              const Divider(height: 1, indent: 55),
              ListTile(
                leading:
                    const Icon(Icons.logout_rounded, color: AppTheme.danger),
                title: Text('Pengingat Check-out',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
                subtitle: Text('Pukul 17:00 WIB',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12)),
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
                subtitle: Text('Agar notifikasi lebih stabil',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () =>
                    NotificationService.requestIgnoreBatteryOptimization(),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Logout button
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

          // const SizedBox(height: 40),
          // Center(
          //   child: Text(
          //     'Versi 1.0.0',
          //     style: GoogleFonts.plusJakartaSans(
          //       fontSize: 12,
          //       color: Theme.of(context).hintColor,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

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
