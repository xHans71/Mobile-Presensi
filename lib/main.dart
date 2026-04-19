// lib/main.dart
// import 'package:attendance_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/attendance_chart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/attendance_history_provider.dart';
import 'providers/home_custom_provider.dart';
import 'data/../providers/profile_provider.dart';
import 'providers/overtime_provider.dart';
import 'screens/overtime_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/settings_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

// Re-export providers for convenience
export 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await NotificationService.init(); // Init plugin & channel notifikasi
  await NotificationService
      .initWorkManager(); // Init WorkManager rescue scheduler
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const AbsensiApp());
}

Widget _resolveHome(AuthProvider auth) {
  // Masih loading session dari SharedPreferences
  if (auth.status == AuthStatus.initial || auth.status == AuthStatus.loading) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  // Sudah ada session → langsung ke home
  if (auth.status == AuthStatus.authenticated) {
    return const MainScreen();
  }

  // Belum login → ke login
  return const LoginScreen();
}

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceHistoryProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceChartProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => HomeCustomProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => OvertimeProvider()),
      ],
      child: Consumer3<ThemeProvider, AuthProvider, HomeCustomProvider>(
        builder: (context, theme, auth, custom, _) {
          final Color seedColor = AppTheme.themeColors[custom.bgColor] ??
              AppTheme.themeColors['gradient_blue']!;

          return MaterialApp(
            title: 'AbsenQu',
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: AppTheme.getLightTheme(seedColor),
            darkTheme: AppTheme.getDarkTheme(seedColor),
            home: _resolveHome(auth),
            routes: {
              '/login': (_) => const LoginScreen(),
              '/home': (_) => const MainScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/overtime': (_) => const OvertimeScreen(),
            },
          );
        },
      ),
    );
  }
}
