// lib/services/auth_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/user_session.dart';
import '../utils/api_config.dart';

class AuthService {
  /// Login dengan no_hp
  /// Returns ApiResponse<UserSession>
  static Future<ApiResponse<UserSession>> login(String noHp) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.login),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'hp1': noHp,
              'imei1': noHp,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      // Response sukses dari server (200-299)
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.fromJson(
          body,
          (data) => UserSession.fromJson(data),
        );
      }

      // Response error dari server (4xx, 5xx) tapi masih ada body JSON
      return ApiResponse.error(
        body['message'] ?? 'Terjadi kesalahan pada server.',
      );
    } on SocketException {
      return ApiResponse.error(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on HttpException {
      return ApiResponse.error('Gagal menghubungi server.');
    } on FormatException {
      return ApiResponse.error('Format response server tidak valid.');
    } catch (e) {
      // Timeout atau error lainnya
      if (e.toString().contains('TimeoutException')) {
        return ApiResponse.error(
          'Koneksi timeout. Periksa koneksi internet Anda.',
        );
      }
      return ApiResponse.error('Terjadi kesalahan: ${e.toString()}');
    }
  }
}
