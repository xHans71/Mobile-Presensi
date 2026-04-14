// lib/screens/check_in_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/attendance_provider.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  Position? _currentPosition;
  String _currentAddress = 'Mengambil lokasi...';
  bool _isLoadingLocation = true;
  bool _hasPermission = false;
  StreamSubscription<Position>? _positionStream;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  File? _imageFile;
  bool _usePhoto = true;
  final MapController _mapController = MapController();
  final ImagePicker _picker = ImagePicker();

  // Ambil koordinat & radius dari AuthProvider (datetime_session)
  // Fallback ke koordinat default jika session belum tersedia
  double get _officeLatitude {
    final auth = context.read<AuthProvider>();
    return auth.officeLatitude;
  }

  double get _officeLongitude {
    final auth = context.read<AuthProvider>();
    return auth.officeLongitude;
  }

  double get _allowedRadius {
    final auth = context.read<AuthProvider>();
    return auth.officeRadius.toDouble();
  }

  bool get _isInRange {
    if (_currentPosition == null) return false;
    final distance = LocationService.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      _officeLatitude,
      _officeLongitude,
    );
    return distance <= _allowedRadius;
  }

  @override
  void initState() {
    super.initState();
    _startClock();
    _initLocation();

    // Refresh status hari ini + inject session untuk validasi radius
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.status == AuthStatus.authenticated) {
        // Inject datetime_session ke AttendanceProvider untuk validasi radius
        context.read<AttendanceProvider>().setDatetimeSession(auth.datetimeSession);
        context.read<AttendanceProvider>().fetchAttendances(
              nik: auth.userNik,
              compCode: auth.compCode,
              token: auth.authToken,
            );
      }
    });
  }

  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  Future<void> _initLocation() async {
    final permission = await LocationService.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _hasPermission = false;
        _isLoadingLocation = false;
        _currentAddress = 'Izin lokasi ditolak';
      });
      return;
    }

    setState(() => _hasPermission = true);
    _startLocationStream();
  }

  void _startLocationStream() {
    _positionStream =
        LocationService.getPositionStream().listen((position) async {
      final address = await LocationService.getAddressFromCoords(
        position.latitude,
        position.longitude,
      );
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _currentAddress = address;
          _isLoadingLocation = false;
        });
        try {
          _mapController.move(
            LatLng(position.latitude, position.longitude),
            15.0,
          );
        } catch (_) {}
      }
    }, onError: (_) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _currentAddress = 'Gagal mendapat lokasi';
        });
      }
    });
  }

  Future<void> _handleAttendance() async {
    if (_currentPosition == null) return;

    // VALIDASI: Wajib foto jika opsi ini aktif
    if (_usePhoto && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Anda wajib mengambil foto selfie terlebih dahulu',
              style: GoogleFonts.plusJakartaSans()),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // VALIDASI: Cek Mock Location & Security Device
    final security = await LocationService.checkSecurity(_currentPosition);
    if (!security['isSafe']) {
      String msg = 'Keamanan Terdeteksi!';
      if (security['isMock'])
        msg = 'Fake GPS terdeteksi! Matikan aplikasi Mock Location.';
      if (security['isRooted'])
        msg = 'HP Terdeteksi Root/Jailbreak. Absensi tidak diizinkan.';
      if (!security['isRealDevice'])
        msg = 'Gunakan perangkat asli, bukan emulator.';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.security_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(msg,
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      return;
    }

    final auth = context.read<AuthProvider>();
    final attendanceProvider = context.read<AttendanceProvider>();
    final today = attendanceProvider.todayAttendance;

    bool success;
    if (today == null) {
      success = await attendanceProvider.checkIn(
        nik: auth.userNik,
        compCode: auth.compCode,
        lat: _currentPosition!.latitude,
        lng: _currentPosition!.longitude,
        locationName: _currentAddress,
        image: _usePhoto ? _imageFile : null,
      );
    } else if (!today.isCheckedOut) {
      success = await attendanceProvider.checkOut(
        nik: auth.userNik,
        compCode: auth.compCode,
        lat: _currentPosition!.latitude,
        lng: _currentPosition!.longitude,
        locationName: _currentAddress,
        image: _usePhoto ? _imageFile : null,
      );
    } else {
      return;
    }

    if (success) {
      // Refresh data di beranda
      attendanceProvider.fetchAttendances(
        nik: auth.userNik,
        compCode: auth.compCode,
        token: auth.authToken,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (today == null ? 'Check-in berhasil!' : 'Check-out berhasil!')
              : 'Gagal. Coba lagi.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        backgroundColor: success ? AppTheme.success : AppTheme.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    // Reset foto setelah berhasil
    if (success) setState(() => _imageFile = null);
  }

  Future<void> _showConfirmationDialog(bool isCheckIn) async {
    final title = isCheckIn ? 'Konfirmasi Masuk' : 'Konfirmasi Pulang';
    final message = isCheckIn
        ? 'Apakah Anda yakin ingin melakukan absensi masuk sekarang?'
        : 'Apakah Anda yakin ingin melakukan absensi pulang sekarang?';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
        content: Text(message, style: GoogleFonts.plusJakartaSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isCheckIn ? AppTheme.primary : AppTheme.danger,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Ya, Lanjutkan',
                style: GoogleFonts.plusJakartaSans(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result == true) {
      _handleAttendance();
    }
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    // Request permission kamera dulu sebelum buka kamera
    final permissionStatus = await Permission.camera.request();

    if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              permissionStatus.isPermanentlyDenied
                  ? 'Izin kamera ditolak permanen. Buka Settings untuk mengaktifkan.'
                  : 'Izin kamera diperlukan untuk foto absensi.',
              style: GoogleFonts.plusJakartaSans(),
            ),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            action: permissionStatus.isPermanentlyDenied
                ? SnackBarAction(
                    label: 'Buka Settings',
                    textColor: Colors.white,
                    onPressed: () => openAppSettings(),
                  )
                : null,
          ),
        );
      }
      return;
    }

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 50,
        maxWidth: 1024,
      );

      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
        });
      }
    } catch (e) {
      debugPrint("Error ambil foto: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal mengakses kamera. Cek izin aplikasi.',
              style: GoogleFonts.plusJakartaSans(),
            ),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final attendanceProvider = context.watch<AttendanceProvider>();
    final todayAttendance = attendanceProvider.todayAttendance;

    final isCheckedIn =
        todayAttendance != null && !todayAttendance.isCheckedOut;
    final isAllDone = todayAttendance?.isCheckedOut ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Absensi'),
        actions: [
          if (_hasPermission)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                setState(() => _isLoadingLocation = true);
                _startLocationStream();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Map section
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                if (_hasPermission && _currentPosition != null)
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      initialZoom: 15,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.attendance_app',
                      ),
                      // Office radius circle (dari datetime_session)
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: LatLng(
                              _officeLatitude,
                              _officeLongitude,
                            ),
                            radius: _allowedRadius,
                            useRadiusInMeter: true,
                            color: AppTheme.success.withOpacity(0.15),
                            borderColor: AppTheme.success.withOpacity(0.4),
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          // Office marker (dari datetime_session)
                          Marker(
                            point: LatLng(
                              _officeLatitude,
                              _officeLongitude,
                            ),
                            child: const Icon(
                              Icons.business_rounded,
                              color: AppTheme.success,
                              size: 32,
                            ),
                          ),
                          // User marker
                          Marker(
                            point: LatLng(
                              _currentPosition!.latitude,
                              _currentPosition!.longitude,
                            ),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.4),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Container(
                    color: isDark ? AppTheme.darkCard : const Color(0xFFE8EAED),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _hasPermission
                                ? Icons.map_outlined
                                : Icons.location_off_outlined,
                            size: 48,
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _hasPermission
                                ? 'Memuat peta...'
                                : 'Izin lokasi diperlukan',
                            style: GoogleFonts.plusJakartaSans(
                              color: isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.lightTextSecondary,
                            ),
                          ),
                          if (!_hasPermission) ...[
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _initLocation,
                              child: const Text('Berikan Izin'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                // Range indicator overlay
                if (_currentPosition != null)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _isInRange ? AppTheme.success : AppTheme.danger,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: (_isInRange
                                    ? AppTheme.success
                                    : AppTheme.danger)
                                .withOpacity(0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isInRange
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isInRange
                                ? 'Dalam jangkauan'
                                : 'Di luar jangkauan',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ).animate().scale(curve: Curves.elasticOut),
                  ),
              ],
            ),
          ),

          // Bottom panel
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clock
                  Center(
                    child: Column(
                      children: [
                        Text(
                          DateFormat('HH:mm:ss').format(_now),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color:
                                isDark ? AppTheme.darkText : AppTheme.lightText,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_now),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // SECTION FOTO (Baru)
                  if (todayAttendance == null ||
                      !todayAttendance.isCheckedOut) ...[
                    // Photo Toggle
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : AppTheme.lightBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: SwitchListTile(
                        value: _usePhoto,
                        onChanged: (val) => setState(() => _usePhoto = val),
                        title: Text('Gunakan Foto Selfie',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: Text('Sangat disarankan untuk validasi absen',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                        secondary: Icon(Icons.camera_front_rounded,
                            color: _usePhoto ? AppTheme.primary : Colors.grey),
                        activeColor: AppTheme.primary,
                        dense: true,
                      ),
                    ),

                    if (_usePhoto) ...[
                      Row(
                        children: [
                          // Preview Foto
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? AppTheme.darkCard : AppTheme.lightBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                              image: _imageFile != null
                                  ? DecorationImage(
                                      image: FileImage(_imageFile!),
                                      fit: BoxFit.cover)
                                  : null,
                            ),
                            child: _imageFile == null
                                ? Icon(Icons.person_outline_rounded,
                                    color: isDark
                                        ? Colors.white24
                                        : Colors.black26)
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Foto Absensi',
                                    style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                Text('Ambil foto selfie untuk verifikasi.',
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: AppTheme.lightTextSecondary)),
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: _takePhoto,
                                  icon: const Icon(Icons.camera_alt_rounded,
                                      size: 18),
                                  label: Text(_imageFile == null
                                      ? 'Buka Kamera Selfie'
                                      : 'Ulangi Foto'),
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        AppTheme.primary.withOpacity(0.1),
                                    foregroundColor: AppTheme.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),
                      const SizedBox(height: 20),
                    ],
                  ],

                  // Location label
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : AppTheme.lightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        if (_isLoadingLocation)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lokasi Saat Ini',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  color: isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.lightTextSecondary,
                                ),
                              ),
                              Text(
                                _currentAddress,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.darkText
                                      : AppTheme.lightText,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (_currentPosition != null)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.gps_fixed_rounded,
                              size: 14,
                              color: AppTheme.success,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Check-in status
                  if (todayAttendance != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.success,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Check-in: ${DateFormat('HH:mm').format(todayAttendance.checkIn)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.success,
                            ),
                          ),
                          if (todayAttendance.isCheckedOut) ...[
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppTheme.danger,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Out: ${DateFormat('HH:mm').format(todayAttendance.checkOut!)}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                  // Action button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: (isAllDone ||
                              _currentPosition == null ||
                              attendanceProvider.isLoading)
                          ? null
                          : () => _showConfirmationDialog(!isCheckedIn),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAllDone
                            ? AppTheme.lightTextSecondary
                            : isCheckedIn
                                ? AppTheme.danger
                                : AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: attendanceProvider.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isAllDone
                                      ? Icons.done_all_rounded
                                      : isCheckedIn
                                          ? Icons.logout_rounded
                                          : Icons.login_rounded,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isAllDone
                                      ? 'Sudah Absen Hari Ini'
                                      : isCheckedIn
                                          ? 'Check Out'
                                          : 'Check In',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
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
        ],
      ),
    );
  }
}
