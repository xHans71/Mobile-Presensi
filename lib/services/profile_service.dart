// lib/services/profile_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/user_profile_model.dart';
import '../utils/api_config.dart';

class ProfileService {
  /// Mendapatkan informasi detail profile user
  static Future<ApiResponse<UserProfileModel>> getPersonalInfo(String nik) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.personalInfo(nik)),
            headers: ApiConfig.headers,
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body['status'] == true && body['data'] != null) {
          return ApiResponse<UserProfileModel>(
            success: true,
            message: body['message'] ?? 'Success',
            data: UserProfileModel.fromJson(body['data']),
          );
        } else {
          return ApiResponse.error(body['message'] ?? 'Data tidak ditemukan.');
        }
      }

      return ApiResponse.error(
        body['message'] ?? 'Terjadi kesalahan pada server.',
      );
    } on SocketException {
      return ApiResponse.error('Tidak dapat terhubung ke server.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return ApiResponse.error('Koneksi timeout.');
      }
      return ApiResponse.error('Terjadi kesalahan: $e');
    }
  }
}
