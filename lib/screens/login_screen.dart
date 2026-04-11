// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _noHpCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _noHpCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(_noHpCtrl.text.trim());

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage.isNotEmpty
                ? auth.errorMessage
                : 'Login gagal. Coba lagi.',
            style: GoogleFonts.plusJakartaSans(),
          ),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isLoading = context.watch<AuthProvider>().isLoading;
    final size = MediaQuery.of(context).size;
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      // Extend body ke belakang status bar & nav bar
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: SizedBox(
          width: size.width,
          height: size.height, // full tinggi layar tanpa terpotong
          child: Stack(
            children: [
              // ── Background fullscreen ──────────────────────────────
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF0A0F1E),
                              const Color(0xFF0D1B3E),
                              const Color(0xFF0A0F1E),
                            ]
                          : [
                              primary.withOpacity(0.06),
                              primary.withOpacity(0.12),
                              Theme.of(context).colorScheme.surface,
                            ],
                    ),
                  ),
                ),
              ),

              // ── Dekoratif lingkaran atas kanan ────────────────────
              Positioned(
                top: -100,
                right: -80,
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primary.withOpacity(isDark ? 0.08 : 0.1),
                  ),
                ),
              ),

              // ── Dekoratif lingkaran bawah kiri ────────────────────
              Positioned(
                bottom: -120,
                left: -70,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: secondary.withOpacity(isDark ? 0.06 : 0.08),
                  ),
                ),
              ),

              // ── Dekoratif lingkaran kecil tambahan ────────────────
              Positioned(
                top: size.height * 0.35,
                right: -40,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: secondary.withOpacity(0.05),
                  ),
                ),
              ),

              // ── Konten utama ───────────────────────────────────────
              SafeArea(
                // bottom: false agar info box tidak terpotong navbar
                bottom: false,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: size.height * 0.08),

                              // ── Logo & Judul ─────────────────────
                              Center(
                                child: Column(
                                  children: [
                                    // Logo: transparan, hanya gambar
                                    SizedBox(
                                      width: 90,
                                      height: 90,
                                      child: Image.asset(
                                        'assets/icon/ico_absenqu.png',
                                        fit: BoxFit.contain,
                                        // Jika gambar punya background putih,
                                        // gunakan BlendMode untuk transparan:
                                        // color: Colors.transparent,
                                      ),
                                    )
                                        .animate()
                                        .scale(
                                          duration: 600.ms,
                                          curve: Curves.elasticOut,
                                        )
                                        .fadeIn(),

                                    const SizedBox(height: 18),

                                    Text(
                                      'PresensiKita',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: isDark
                                            ? AppTheme.darkText
                                            : AppTheme.lightText,
                                      ),
                                    )
                                        .animate(delay: 200.ms)
                                        .slideY(begin: 0.3)
                                        .fadeIn(),

                                    const SizedBox(height: 6),

                                    Text(
                                      'Sistem Absensi Digital',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        color: isDark
                                            ? AppTheme.darkTextSecondary
                                            : AppTheme.lightTextSecondary,
                                      ),
                                    )
                                        .animate(delay: 300.ms)
                                        .slideY(begin: 0.3)
                                        .fadeIn(),
                                  ],
                                ),
                              ),

                              SizedBox(height: size.height * 0.07),

                              // ── Label Form ───────────────────────
                              Text(
                                'Masuk',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppTheme.darkText
                                      : AppTheme.lightText,
                                ),
                              )
                                  .animate(delay: 400.ms)
                                  .slideX(begin: -0.2)
                                  .fadeIn(),

                              const SizedBox(height: 4),

                              Text(
                                'Masukkan nomor HP yang terdaftar',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.lightTextSecondary,
                                ),
                              )
                                  .animate(delay: 450.ms)
                                  .slideX(begin: -0.2)
                                  .fadeIn(),

                              const SizedBox(height: 24),

                              // ── Input No HP ──────────────────────
                              TextFormField(
                                controller: _noHpCtrl,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark
                                      ? AppTheme.darkText
                                      : AppTheme.lightText,
                                  fontSize: 16,
                                  letterSpacing: 1,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Nomor HP',
                                  hintText: '08xxxxxxxxxx',
                                  prefixIcon: Icon(
                                    Icons.phone_android_rounded,
                                    color: primary,
                                  ),
                                  labelStyle: GoogleFonts.plusJakartaSans(
                                    color: isDark
                                        ? AppTheme.darkTextSecondary
                                        : AppTheme.lightTextSecondary,
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Nomor HP wajib diisi';
                                  }
                                  if (v.length < 10 || v.length > 13) {
                                    return 'Nomor HP tidak valid (10-13 digit)';
                                  }
                                  if (!v.startsWith('08') &&
                                      !v.startsWith('628')) {
                                    return 'Nomor HP harus diawali 08 atau 628';
                                  }
                                  return null;
                                },
                              )
                                  .animate(delay: 500.ms)
                                  .slideY(begin: 0.2)
                                  .fadeIn(),

                              const SizedBox(height: 24),

                              // ── Tombol Masuk ─────────────────────
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    disabledBackgroundColor:
                                        AppTheme.primary.withOpacity(0.6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            color: onPrimary,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                      : Text(
                                          'Masuk',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: onPrimary,
                                          ),
                                        ),
                                ),
                              )
                                  .animate(delay: 600.ms)
                                  .slideY(begin: 0.3)
                                  .fadeIn(),

                              // Ruang bawah sebelum info box
                              SizedBox(height: size.height * 0.06),
                            ],
                          ),
                        ),
                      ),

                      // ── Info box: selalu di bawah, tidak terpotong ──
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          28,
                          12,
                          28,
                          // Tambah padding bawah untuk menghindari navbar
                          MediaQuery.of(context).padding.bottom + 20,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: primary.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Login menggunakan nomor HP terdaftar',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ).animate(delay: 700.ms).fadeIn(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
