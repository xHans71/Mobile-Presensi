// lib/providers/profile_provider.dart
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';
import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  UserProfileModel? _profile;
  bool _isLoading = false;
  String _errorMessage = '';

  UserProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchProfile(String nik) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await ProfileService.getPersonalInfo(nik);

    if (result.success && result.data != null) {
      _profile = result.data;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearProfile() {
    _profile = null;
    notifyListeners();
  }
}
