// lib/services/bill.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/bill_model.dart';
import 'url.dart';

class BillService {
  // Get all bills (Admin only)
  Future<List<BillModel>> getBills(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL/bills?page=1&quantity=100'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        return data.map((json) => BillModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getBills: $e');
      return [];
    }
  }

  // Get bills for logged in customer (Customer only)
  Future<List<BillModel>> getMyBills(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL/bills/me?page=1&quantity=100'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        return data.map((json) => BillModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getMyBills: $e');
      return [];
    }
  }

  // Create bill (Admin only)
  Future<Map<String, dynamic>> insertBill(String token, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/bills'),
            headers: headers(token),
            body: jsonEncode({
              'customer_id': data['customer_id'],
              'month': data['month'],
              'year': data['year'],
              'measurement_number': data['measurement_number'],
              'usage_value': data['usage_value'],
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? 'Insert bill failed',
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Update bill (Admin only)
  Future<Map<String, dynamic>> updateBill(String token, int id, Map<String, dynamic> data) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$BASE_URL/bills/$id'),
            headers: headers(token),
            body: jsonEncode({
              if (data.containsKey('month')) 'month': data['month'],
              if (data.containsKey('year')) 'year': data['year'],
              if (data.containsKey('measurement_number')) 'measurement_number': data['measurement_number'],
              if (data.containsKey('usage_value')) 'usage_value': data['usage_value'],
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? 'Update bill failed',
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Delete bill (Admin only)
  Future<Map<String, dynamic>> hapusBill(String token, int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$BASE_URL/bills/$id'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': body['message'] ?? 'Delete bill failed',
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}