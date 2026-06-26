import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/payment_model.dart';
import 'url.dart';

class PaymentService {
  // GET /payments/me - Ambil semua payment milik customer
  Future<List<PaymentModel>> getMyPayments(String token,
      {int page = 1, int quantity = 100, String search = ''}) async {
    try {
      final queryParams =
          '?page=$page&quantity=$quantity${search.isNotEmpty ? '&search=$search' : ''}';
      final response = await http
          .get(
            Uri.parse('$BASE_URL/payments/me$queryParams'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        return data.map((json) => PaymentModel.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      print('Error getMyPayments: Tidak ada koneksi internet');
      return [];
    } on TimeoutException {
      print('Error getMyPayments: Koneksi timeout');
      return [];
    } catch (e) {
      print('Error getMyPayments: $e');
      return [];
    }
  }

  // GET /payments/me/{id} - Ambil detail payment berdasarkan ID
  Future<PaymentModel?> getPaymentById(String token, int id) async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL/payments/me/$id'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'] ?? {};
        return PaymentModel.fromJson(data);
      }
      return null;
    } on SocketException {
      print('Error getPaymentById: Tidak ada koneksi internet');
      return null;
    } on TimeoutException {
      print('Error getPaymentById: Koneksi timeout');
      return null;
    } catch (e) {
      print('Error getPaymentById: $e');
      return null;
    }
  }

  // POST /payments - Upload bukti pembayaran
  Future<Map<String, dynamic>> createPayment(
      String token, int billId, File file) async {
    try {
      // Validasi file extension
      final ext = file.path.split('.').last.toLowerCase();
      const allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp'];

      if (!allowedExtensions.contains(ext)) {
        return {
          'success': false,
          'message':
              'Format file tidak didukung. Gunakan: JPG, JPEG, PNG, GIF, BMP',
        };
      }

      // Map extension ke mime type
      final mimeTypeMap = {
        'jpg': 'image/jpeg',
        'jpeg': 'image/jpeg',
        'png': 'image/png',
        'gif': 'image/gif',
        'bmp': 'image/bmp',
      };
      final mimeType = mimeTypeMap[ext] ?? 'image/jpeg';

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$BASE_URL/payments'),
      );
      request.headers.addAll(multipartHeaders(token));
      request.fields['bill_id'] = billId.toString();

      // Tambah file dengan mime type yang benar
      final multipartFile = http.MultipartFile(
        'file',
        file.openRead(),
        await file.length(),
        filename: file.path.split('/').last,
        contentType: http.MediaType.parse(mimeType),
      );
      request.files.add(multipartFile);

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = body['data'] ?? {};
        return {
          'success': true,
          'message': body['message'] ?? 'Bukti pembayaran berhasil diunggah',
          'data': PaymentModel.fromJson(data),
        };
      }
      return {
        'success': false,
        'message': body['message'] ?? 'Gagal mengunggah bukti pembayaran',
      };
    } on SocketException {
      return {'success': false, 'message': 'Tidak ada koneksi internet'};
    } on TimeoutException {
      return {'success': false, 'message': 'Koneksi timeout, coba lagi'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // GET /payments (untuk admin) - Ambil semua payment
  Future<List<PaymentModel>> getPayments(String token,
      {int page = 1, int quantity = 100, String search = ''}) async {
    try {
      final queryParams =
          '?page=$page&quantity=$quantity${search.isNotEmpty ? '&search=$search' : ''}';
      final response = await http
          .get(
            Uri.parse('$BASE_URL/payments$queryParams'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        return data.map((json) => PaymentModel.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      print('Error getPayments: Tidak ada koneksi internet');
      return [];
    } on TimeoutException {
      print('Error getPayments: Koneksi timeout');
      return [];
    } catch (e) {
      print('Error getPayments: $e');
      return [];
    }
  }

  // PATCH /payments/{id} - Verifikasi/terima payment (admin)
  Future<Map<String, dynamic>> acceptPayment(
      String token, int paymentId) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$BASE_URL/payments/$paymentId'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      final isSuccess =
          response.statusCode == 200 || response.statusCode == 201;

      return {
        'success': isSuccess,
        'message': body['message'] ??
            (isSuccess
                ? 'Pembayaran berhasil diverifikasi'
                : 'Gagal verifikasi pembayaran'),
        'data': isSuccess ? PaymentModel.fromJson(body['data'] ?? {}) : null,
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'Tidak ada koneksi internet',
        'data': null
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Koneksi timeout, coba lagi',
        'data': null
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
        'data': null
      };
    }
  }

  // DELETE /payments/{id} - Reject payment (admin)
  Future<Map<String, dynamic>> rejectPayment(
      String token, int paymentId) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$BASE_URL/payments/$paymentId'),
            headers: headers(token),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      final isSuccess =
          response.statusCode == 200 || response.statusCode == 201;

      return {
        'success': isSuccess,
        'message': body['message'] ??
            (isSuccess ? 'Pembayaran ditolak' : 'Gagal menolak pembayaran'),
        'data': isSuccess ? PaymentModel.fromJson(body['data'] ?? {}) : null,
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'Tidak ada koneksi internet',
        'data': null
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Koneksi timeout, coba lagi',
        'data': null
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
        'data': null
      };
    }
  }
}
