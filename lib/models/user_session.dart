// lib/models/user_session.dart

/// Model untuk data kantor yang datang dari response login
class KantorModel {
  final String nama;
  final double latitude;
  final double longitude;
  final int radius;

  KantorModel({
    required this.nama,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });

  factory KantorModel.fromJson(Map<String, dynamic> json) => KantorModel(
        nama: json['nama'] ?? '',
        latitude: (json['latitude'] ?? 0).toDouble(),
        longitude: (json['longitude'] ?? 0).toDouble(),
        radius: json['radius'] ?? 300,
      );

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
      };
}

/// Model untuk data user yang datang dari response login
class UserSession {
  final int id;
  final String nik;
  final String nama;
  final String comp_code;
  final String hp;
  final String email;
  final String url_foto;
  final String api_branch;
  final String konci_seuneu;

  UserSession({
    required this.id,
    required this.nik,
    required this.nama,
    required this.comp_code,
    required this.hp,
    required this.email,
    required this.url_foto,
    required this.api_branch,
    required this.konci_seuneu,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    // Response "data" berisi token + user
    final user = json['user'] as Map<String, dynamic>? ?? json;

    return UserSession(
      id: user['id'] ?? 0,
      nik: user['nik'] ?? '',
      nama: user['nama'] ?? '',
      comp_code: user['comp_code'] ?? '',
      hp: user['hp'] ?? '',
      email: user['email'] ?? '',
      url_foto: user['url_foto'] ?? '',
      api_branch: user['api_branch'] ?? '',
      konci_seuneu: user['konci_seuneu'] ?? '',
    );
  }

  /// Konversi ke Map untuk disimpan ke SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'nik': nik,
        'nama': nama,
        'comp_code': comp_code,
        'hp': hp,
        'email': email,
        'url_foto': url_foto,
        'api_branch': api_branch,
        'konci_seuneu': konci_seuneu,
      };
}
