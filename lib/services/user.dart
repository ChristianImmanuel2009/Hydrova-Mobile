// services/user.dart
import 'dart:async';   // ← tambahan ini saja yang baru
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user_login.dart';
import '../models/admin_model.dart';
import '../models/customer_model.dart';
import 'url.dart';

class UserService {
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
        'message': body['message'] ?? 'Registration failed',
      };
    } on SocketException {
      return {'success': false, 'message': 'No internet connection'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/auth'),
            headers: publicHeaders(),
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = body['data'] ?? body;
        final token = data['token'] ?? body['token'] ?? '';
        final role  = data['role']  ?? body['role']  ?? '';

        if (token.isEmpty) {
          return {'success': false, 'message': 'Token tidak ditemukan'};
        }

        return {
          'success': true,
          'user': UserLogin(token: token, role: role),
          'username': username,
        };
      }

      return {
        'success': false,
        'message': body['message'] ?? 'Login gagal (${response.statusCode})',
      };
    } on SocketException {
      return {'success': false, 'message': 'Tidak ada koneksi internet'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout, coba lagi'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<AdminModel?> getAdminProfile(String token) async {
    try {
      final response = await http
          .get(Uri.parse('$BASE_URL/admins/me'), headers: headers(token))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'] ?? body;
        return AdminModel.fromJson(data is Map ? data : body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<CustomerModel?> getCustomerProfile(String token) async {
    try {
      final response = await http
          .get(Uri.parse('$BASE_URL/customers/me'), headers: headers(token))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'] ?? body;
        return CustomerModel.fromJson(data is Map ? data : body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}