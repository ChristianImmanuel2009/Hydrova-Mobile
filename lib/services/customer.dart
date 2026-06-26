// lib/services/customer.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';
import 'url.dart';

class CustomerService {
  Future<List<CustomerModel>> getCustomers(String token, {int page = 1, int quantity = 100, String search = ''}) async {
    try {
      final queryParams = '?page=$page&quantity=$quantity${search.isNotEmpty ? '&search=$search' : ''}';
      final response = await http
          .get(
            Uri.parse('$BASE_URL/customers$queryParams'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));
          
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        return data.map((e) => CustomerModel.fromJson(e)).toList();
      }
      return [];
    } on SocketException {
      print('Error getCustomers: Tidak ada koneksi internet');
      return [];
    } on TimeoutException {
      print('Error getCustomers: Koneksi timeout');
      return [];
    } catch (e) {
      print('Error getCustomers: $e');
      return [];
    }
  }

  Future<CustomerModel?> getCustomerProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL/customers/me'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'] ?? body;
        return CustomerModel.fromJson(data);
      }
      return null;
    } on SocketException {
      print('Error getCustomerProfile: Tidak ada koneksi internet');
      return null;
    } on TimeoutException {
      print('Error getCustomerProfile: Koneksi timeout');
      return null;
    } catch (e) {
      print('Error getCustomerProfile: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> insertCustomer(String token, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/customers'),
            headers: headers(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
          
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? '',
      };
    } on SocketException {
      return {'success': false, 'message': 'Tidak ada koneksi internet'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout, coba lagi'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateCustomer(String token, int id, Map<String, dynamic> data) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$BASE_URL/customers/$id'),
            headers: headers(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
          
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? '',
      };
    } on SocketException {
      return {'success': false, 'message': 'Tidak ada koneksi internet'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout, coba lagi'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteCustomer(String token, int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$BASE_URL/customers/$id'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));
          
      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? '',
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