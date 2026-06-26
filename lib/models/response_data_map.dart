// models/response_data_map.dart
// Generic response wrapper for single-object API responses

class ResponseDataMap {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  ResponseDataMap({
    required this.success,
    required this.message,
    this.data,
  });

  factory ResponseDataMap.fromJson(Map<String, dynamic> json) {
    return ResponseDataMap(
      success: json['success'] ?? json['status'] == 'success',
      message: json['message'] ?? '',
      data: json['data'] is Map<String, dynamic> ? json['data'] : null,
    );
  }
}
