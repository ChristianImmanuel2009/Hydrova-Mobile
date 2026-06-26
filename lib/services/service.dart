// lib/services/service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/service_model.dart';
import 'url.dart';

class ServiceService {
  Future<List<ServiceModel>> getServices(String token, {int page = 1, int quantity = 100, String search = ''}) async {
    try {
      final queryParams = '?page=$page&quantity=$quantity${search.isNotEmpty ? '&search=$search' : ''}';
      final response = await http
          .get(
            Uri.parse('$BASE_URL/services$queryParams'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List list = body['data'] ?? [];
        return list.map((e) => ServiceModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error getServices: $e');
      return [];
    }
  }

  Future<bool> insertService(String token, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/services'),
            headers: headers(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error insertService: $e');
      return false;
    }
  }

  Future<bool> updateService(String token, int id, Map<String, dynamic> data) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$BASE_URL/services/$id'),
            headers: headers(token),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error updateService: $e');
      return false;
    }
  }

  Future<bool> deleteService(String token, int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$BASE_URL/services/$id'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error deleteService: $e');
      return false;
    }
  }
}