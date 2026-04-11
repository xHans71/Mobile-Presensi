// lib/utils/api_config.dart

class ApiConfig {
  // Ganti sesuai environment lo:
  // - Emulator Android  : http://10.0.2.2:8000
  // - Device fisik+ngrok: https://xxxx.ngrok.io
  // - Device fisik+LAN  : http://192.168.x.x:8000
  // static const String baseUrl = 'http://sans.mitra_presensi.local';
  static const String baseUrl = 'http://103.121.122.144:8123';

  static const String apiUrl = '$baseUrl';

  // Endpoints
  static const String login = '$baseUrl/AuthMobile/login';

  static const String dashboardMenu = '$baseUrl/dashboard/Dashboard/info_data';
  static const String absensiInput = '$apiUrl/absensi/AbsensiInput/do_input';
  static const String absensiList = '$apiUrl/absensi/AbsensiList/list_data';

  // Headers default
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Headers dengan token (setelah login)
  static Map<String, String> headersWithToken(String token) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // Endpoint Absensi
  static String absensiToday(String nik, String compCode) =>
      '$baseUrl/absensi/AbsensiList/today?nik=$nik&comp_code=$compCode';

  static String absensiRiwayat(String nik, String compCode) =>
      '$baseUrl/absensi/AbsensiList/riwayat?nik=$nik&comp_code=$compCode';

  static String personalInfo(String nik) =>
      '$baseUrl/personal/personalinfo/data?id=$nik';
}
