// lib/services/auth.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user_login.dart';
import 'url.dart';

class AuthService {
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
        final token = data['token'] ?? '';
        final role = data['role'] ?? '';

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
}