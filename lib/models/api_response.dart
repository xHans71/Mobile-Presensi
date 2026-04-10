// lib/models/api_response.dart

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse<T>(
      success: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] != null && fromData != null)
          ? fromData(json['data'])
          : null,
    );
  }

  // Factory untuk error lokal (network error, timeout, dll)
  factory ApiResponse.error(String message) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
    );
  }
}
