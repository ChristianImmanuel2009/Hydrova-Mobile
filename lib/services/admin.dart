// lib/services/admin.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/admin_model.dart';
import 'url.dart';

class AdminService {
  Future<Map<String, dynamic>> registerAdmin(Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/admins'),
            headers: publicHeaders(),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? 'Registrasi gagal',
      };
    } on SocketException {
      return {'success': false, 'message': 'No internet connection'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<AdminModel?> getAdminProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL/admins/me'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'] ?? body;
        return AdminModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getAdminProfile: $e');
      return null;
    }
  }
}