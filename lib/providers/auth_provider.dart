// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../models/datetime_session.dart';
import '../models/user_session.dart';
import '../services/auth_service.dart';
import '../services/datetime_service.dart';
import '../services/session_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  UserSession? _session;
  AuthStatus _status = AuthStatus.initial;
  String _errorMessage = '';

  DateTimeSession? _datetimeSession;
  DateTimeSession? get datetimeSession => _datetimeSession;

  UserSession? get session => _session;
  AuthStatus get status => _status;
  String get errorMessage => _errorMessage;

  bool get isLoggedIn => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  // Shortcut getters biar gampang diakses di UI
  String get userName => _session?.nama ?? '';
  String get userPhone => _session?.hp ?? '';
  String get userNik => _session?.nik ?? '';
  String get compCode => _session?.comp_code ?? '';
  String get authToken => _session?.konci_seuneu ?? '';
  String get userFoto => _session?.url_foto ?? '';

  double get lat =>
      double.tryParse(_datetimeSession?.latitude ?? '') ?? -6.9175;
  double get lng =>
      double.tryParse(_datetimeSession?.longitude ?? '') ?? 107.6191;
  int get radius => int.tryParse(_datetimeSession?.radius ?? '') ?? 300;

  double get officeLatitude => lat;
  double get officeLongitude => lng;
  int get officeRadius => radius;

  AuthProvider() {
    _restoreSession();
  }

  /// Cek session tersimpan saat app start
  Future<void> _restoreSession() async {
    _status = AuthStatus.loading;
    notifyListeners();

    final savedSession = await SessionService.getSession();
    if (savedSession != null) {
      _session = savedSession;
      _status = AuthStatus.authenticated;
      await syncDatetime();
    } else {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<void> syncDatetime() async {
    if (_session == null) return;

    // Attempt remote fetch
    final remoteSession = await DatetimeService.getRemoteSession(
      _session!.nik,
      _session!.comp_code,
    );

    if (remoteSession != null) {
      _datetimeSession = remoteSession;
    } else {
      // Fallback local
      final savedSession = await DatetimeService.getSession();
      if (savedSession != null) {
        _datetimeSession = savedSession;
      }
    }
    notifyListeners();
  }

  /// Login dengan no_hp
  Future<bool> login(String noHp) async {
    _status = AuthStatus.loading;
    _errorMessage = '';
    notifyListeners();

    final result = await AuthService.login(noHp);

    if (result.success && result.data != null) {
      _session = result.data;
      await SessionService.saveSession(_session!);
      _status = AuthStatus.authenticated;
      await syncDatetime();
      notifyListeners();
      return true;
    }

    _errorMessage = result.message;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return false;
  }

  /// Logout - hapus semua session
  Future<void> logout() async {
    await SessionService.clearSession();
    _session = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = '';
    notifyListeners();
  }
}
