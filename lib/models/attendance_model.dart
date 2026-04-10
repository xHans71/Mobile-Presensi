// lib/models/attendance_model.dart

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String avatarUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    this.avatarUrl = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'Karyawan',
        department: json['department'] ?? '',
        avatarUrl: json['avatar_url'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'department': department,
        'avatar_url': avatarUrl,
      };
}

class AttendanceModel {
  final String id;
  final String userId;
  final DateTime checkIn;
  final DateTime? checkOut;
  final double latitude;
  final double longitude;
  final String locationName;
  final String status; // 'hadir', 'telat', 'izin', 'sakit'
  final String? notes;
  final String? image; // Tambahkan ini
  final String? jmlHadir;
  final String? jmlTelat;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.checkIn,
    this.checkOut,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.status,
    this.notes,
    this.image,
    this.jmlHadir,
    this.jmlTelat,
  });

  bool get isCheckedOut => checkOut != null;

  Duration? get workDuration {
    if (checkOut == null) return null;
    return checkOut!.difference(checkIn);
  }

  String get workDurationFormatted {
    if (workDuration == null) return '-';
    final hours = workDuration!.inHours;
    final minutes = workDuration!.inMinutes.remainder(60);
    return '${hours}j ${minutes}m';
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    // Parse timestamp (dd-MM-yyyy HH:mm:ss atau serupa)
    DateTime? parseDate(String? dtStr) {
      if (dtStr == null || dtStr.isEmpty) return null;
      try {
        // Coba metode iso standard dulu (untuk mock sebelumnya)
        return DateTime.parse(dtStr);
      } catch (_) {
        try {
          // Parse manual untuk format API: "09-04-2026 08:19:54"
          // Format bisa bervariasi, kita pecah sendiri
          final parts = dtStr.split(' ');
          if (parts.length == 2) {
            final dateParts = parts[0].split('-');
            final timeParts = parts[1].split(':');
            if (dateParts.length == 3 && timeParts.length >= 2) {
              return DateTime(
                int.parse(dateParts[2]), // Year
                int.parse(dateParts[1]), // Month
                int.parse(dateParts[0]), // Day
                int.parse(timeParts[0]), // Hour
                int.parse(timeParts[1]), // Minute
                timeParts.length > 2 ? int.parse(timeParts[2]) : 0, // Second
              );
            }
          }
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    // Adaptasi mapping dari mock ke API production (Today vs History)
    // Keys used in Today API: JAM_IN_V2, JAM_OUT_V2, NIK, LOKASI, ABS_TYPE_DESC
    // Keys used in History API: masuk, keluar, nik, lokasi, status

    final checkInStr = json['JAM_IN_V2'] ?? json['masuk'] ?? json['check_in'];
    final checkOutStr =
        json['JAM_OUT_V2'] ?? json['keluar'] ?? json['check_out'];
    final nik = json['NIK'] ?? json['nik'] ?? json['user_id'] ?? '';
    final lokasi =
        json['LOKASI'] ?? json['lokasi'] ?? json['location_name'] ?? '';
    final statusRaw = json['ABS_TYPE_DESC'] ?? json['status'] ?? 'hadir';
    final id = json['id'] ??
        (json['nik'] != null ? '${json['nik']}_${json['tanggal']}' : null) ??
        '${nik}_${json['TGL'] ?? DateTime.now().toIso8601String()}';
    final jmlHadir = json['JML_HADIR'] ?? json['jmlHadir'] ?? '0';
    final jmlTelat = json['JML_TELAT'] ?? json['jmlTelat'] ?? '0';

    final AttendanceModel attendance = AttendanceModel(
      id: id,
      userId: nik,
      checkIn: parseDate(checkInStr) ?? DateTime.now(),
      checkOut: parseDate(checkOutStr),
      latitude: double.tryParse(json['LATITUDE']?.toString() ??
              json['latitude']?.toString() ??
              '0') ??
          0,
      longitude: double.tryParse(json['LONGITUDE']?.toString() ??
              json['longitude']?.toString() ??
              '0') ??
          0,
      locationName: lokasi,
      status: statusRaw.toString().toLowerCase(),
      notes: json['REMARK'] ?? json['remark'] ?? json['notes'],
      image: json['FOTO_MASUK'] ?? json['foto_masuk'] ?? json['image'],
      jmlHadir: jmlHadir.toString(),
      jmlTelat: jmlTelat.toString(),
    );

    return attendance;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'NIK': userId,
        'JAM_IN_V2': checkIn.toIso8601String(),
        'JAM_OUT_V2': checkOut?.toIso8601String(),
        'LATITUDE': latitude,
        'LONGITUDE': longitude,
        'LOKASI': locationName,
        'ABS_TYPE_DESC': status,
        'REMARK': notes,
        'FOTO_MASUK': image,
        'jml_hadir': jmlHadir,
        'jml_telat': jmlTelat,
      };
}
