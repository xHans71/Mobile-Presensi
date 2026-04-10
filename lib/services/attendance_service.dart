// lib/services/attendance_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/api_response.dart';
import '../models/attendance_history_response.dart';
import '../models/attendance_model.dart';
import '../utils/api_config.dart';

class AttendanceService {
  /// Mendapatkan riwayat absen hari ini
  static Future<ApiResponse<AttendanceModel?>> getTodayAttendance({
    required String nik,
    required String compCode,
    required String token,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.absensiToday(nik, compCode)),
            headers: ApiConfig.headersWithToken(token),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body['status'] == true && body['data'] != null) {
          // Parse data sebagai AttendanceModel
          return ApiResponse.fromJson(
            body,
            (data) => AttendanceModel.fromJson(data),
          );
        } else {
          // Data mungkin tidak ada untuk hari ini
          return ApiResponse(
            success: true,
            message: body['message'] ?? 'Data not found',
            data: null,
          );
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

  /// Mendapatkan riwayat absen secara list (history) dengan filter periode
  static Future<ApiResponse<AttendanceHistoryResponse?>> getAttendanceHistory({
    required String nik,
    required String compCode,
    required String periode,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final queryParams = {
        'id': nik,
        'comp_code': compCode,
        'periode': periode,
        'start_date': startDate,
        'end_date': endDate,
      };

      final uri = Uri.parse(ApiConfig.absensiList)
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body['status'] == true && body['data'] != null) {
          return ApiResponse<AttendanceHistoryResponse?>(
            success: true,
            message: body['message'] ?? 'Success',
            data: AttendanceHistoryResponse.fromJson(body['data']),
          );
        } else {
          return ApiResponse<AttendanceHistoryResponse?>(
            success: true,
            message: body['message'] ?? 'Data not found',
            data: null,
          );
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

  /// Mendapatkan riwayat absen untuk dashboard (Recent History)
  static Future<ApiResponse<List<AttendanceModel>>> getAttedanceRiwayat({
    required String nik,
    required String compCode,
    required String token,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.absensiRiwayat(nik, compCode)),
            headers: ApiConfig.headersWithToken(token),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body['status'] == true && body['data'] != null) {
          final listData = body['data'] as List? ?? [];
          return ApiResponse<List<AttendanceModel>>(
            success: true,
            message: body['message'] ?? 'Success',
            data: listData.map((d) => AttendanceModel.fromJson(d)).toList(),
          );
        } else {
          return ApiResponse<List<AttendanceModel>>(
            success: true,
            message: body['message'] ?? 'Data not found',
            data: [],
          );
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

  /// Submit Absensi (Check-in/Out) - POST Multipart
  static Future<ApiResponse<bool>> submitAttendance({
    required String nik,
    required String compCode,
    required String type, // "1" for check-in, "2" for check-out? Or as per API
    required double lat,
    required double lng,
    required String lokasi,
    required String device,
    File? foto,
  }) async {
    try {
      final request =
          http.MultipartRequest('POST', Uri.parse(ApiConfig.absensiInput));

      // Fields
      request.fields['id'] = nik;
      request.fields['comp_code'] = compCode;
      request.fields['jam'] =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      request.fields['type'] = type;
      request.fields['long'] = lng.toString();
      request.fields['lat'] = lat.toString();
      request.fields['lokasi'] = lokasi;
      request.fields['device'] = device;

      // File
      if (foto != null) {
        // multipartFile form stream
        final multipartFile = await http.MultipartFile.fromPath(
          'foto_absen',
          foto.path,
        );
        request.files.add(multipartFile);
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body['status'] == true) {
          return ApiResponse(
              success: true, message: body['message'] ?? 'Success', data: true);
        }
      }

      return ApiResponse.error(body['message'] ?? 'Gagal menyimpan absensi.');
    } catch (e) {
      return ApiResponse.error('Gagal mengirim data: $e');
    }
  }
}
