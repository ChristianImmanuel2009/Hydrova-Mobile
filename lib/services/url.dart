// lib/services/url.dart
import 'package:flutter/foundation.dart';

class AppUrl {
  // Base URL
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
  static const String ownerToken = '3b154cde71f710fdab46f16f1f7a6cfd01f1b83f';
  static const String appToken = 'da90760feb89bf96e5ac0f1029fc370c9f4597ba';

  // ── Auth ───────────────────────────────
  static const String login = '/auth';

  // ── Admin ──────────────────────────────
  static const String admins = '/admins';
  static const String adminMe = '/admins/me';
  static String adminById(int id) => '/admins/$id';

  // ── Service ────────────────────────────
  static const String services = '/services';
  static String serviceById(int id) => '/services/$id';

  // ── Customer ───────────────────────────
  static const String customers = '/customers';
  static const String customerMe = '/customers/me';
  static String customerById(int id) => '/customers/$id';

  // ── Bill ───────────────────────────────
  static const String bills = '/bills';
  static const String billsMe = '/bills/me';
  static String billById(int id) => '/bills/$id';

  // ── Payment ────────────────────────────
  static const String payments = '/payments';
  static const String paymentsMe = '/payments/me';
  static String paymentById(int id) => '/payments/$id';
  static String acceptPayment(int id) => '/payments/$id/accept';
  static String rejectPayment(int id) => '/payments/$id/reject';
  
  // Payment Proof
  static String paymentProof(String fileName) => '$baseUrl/payment-proof/$fileName';
  
  // Helper method untuk query params
  static String withPagination(String endpoint, {int page = 1, int limit = 100, String search = ''}) {
    final params = <String>[];
    params.add('page=$page');
    params.add('quantity=$limit');
    if (search.isNotEmpty) params.add('search=$search');
    return '$endpoint?${params.join('&')}';
  }
}

// 🔥 Untuk backward compatibility dengan kode lama, export juga constants
@Deprecated('Use AppUrl instead')
const String BASE_URL = AppUrl.baseUrl;

@Deprecated('Use AppUrl.ownerToken instead')
const String OWNER_TOKEN = AppUrl.ownerToken;

// Headers
Map<String, String> headers(String token) => {
  'Authorization': 'Bearer $token',
  'APP-KEY': AppUrl.ownerToken,
  'Content-Type': 'application/json',
};

Map<String, String> publicHeaders() => {
  'APP-KEY': AppUrl.ownerToken,
  'Content-Type': 'application/json',
};

Map<String, String> multipartHeaders(String token) => {
  'Authorization': 'Bearer $token',
  'APP-KEY': AppUrl.ownerToken,
  // Jangan set Content-Type untuk multipart, biar dart yang handle
};