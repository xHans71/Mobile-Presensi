import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:safe_device/safe_device.dart';
import 'package:flutter/foundation.dart';

class LocationService {
  /// Cek apakah perangkat aman (tidak root/jailbreak/mock)
  static Future<Map<String, dynamic>> checkSecurity(Position? position) async {
    bool isMock = false;
    bool isRooted = false;
    bool isRealDevice = true;

    try {
      // 1. Cek Mock Location dari Geolocator (Android)
      if (position != null && position.isMocked) {
        isMock = true;
      }

      // 2. Cek komprehensif dari safe_device
      final bool safeMock = await SafeDevice.isMockLocation;
      if (safeMock) isMock = true;

      isRooted = await SafeDevice.isJailBroken;

      // Khusus untuk development, real device check bisa di-skip
      if (!kDebugMode) {
        isRealDevice = await SafeDevice.isRealDevice;
      }
    } catch (e) {
      debugPrint("Security Check Error: $e");
    }

    return {
      'isSafe': !isMock && !isRooted && isRealDevice,
      'isMock': isMock,
      'isRooted': isRooted,
      'isRealDevice': isRealDevice,
    };
  }

  static Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  static Future<bool> isPermissionGranted() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  static Future<Position?> getCurrentPosition() async {
    final hasPermission = await isPermissionGranted();
    if (!hasPermission) return null;

    try {
      return await Geolocator.getCurrentPosition()
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      return null;
    } catch (e) {
      return null;
    }
  }

  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update tiap 10 meter
      ),
    );
  }

  static Future<String> getAddressFromCoords(
    double lat,
    double lng,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return 'Lokasi tidak diketahui';

      final place = placemarks.first;
      final parts = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
      ].where((p) => p != null && p.isNotEmpty).toList();

      return parts.join(', ');
    } catch (e) {
      return 'Gagal mendapat alamat';
    }
  }

  static double calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }
}
