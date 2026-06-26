// models/response_data_list.dart
// Generic response wrapper for list/array API responses

class ResponseDataList {
  final bool success;
  final String message;
  final List<dynamic> data;

  ResponseDataList({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ResponseDataList.fromJson(Map<String, dynamic> json) {
    return ResponseDataList(
      success: json['success'] ?? json['status'] == 'success',
      message: json['message'] ?? '',
      data: json['data'] is List ? List<dynamic>.from(json['data']) : [],
    );
  }
}
