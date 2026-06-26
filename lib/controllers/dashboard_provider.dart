// lib/controllers/dashboard_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/bill_model.dart';
import '../models/payment_model.dart';
import '../services/bill.dart';
import '../services/payment.dart';

class DashboardProvider extends ChangeNotifier {
  List<BillModel> _myBills = [];
  List<PaymentModel> _myPayments = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  List<BillModel> get myBills => _myBills;
  List<PaymentModel> get myPayments => _myPayments;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;

  int get unpaidBillsCount =>
      _myBills.where((b) => b.status == 'UNPAID').length;
  int get pendingBillsCount =>
      _myBills.where((b) => b.status == 'PENDING').length;
  int get verifiedBillsCount =>
      _myBills.where((b) => b.status == 'VERIFIED').length;

  double get totalUnpaidAmount => _myBills
      .where((b) => b.status == 'UNPAID')
      .fold<double>(0, (sum, b) => sum + b.totalPrice);

  BillModel? get firstUnpaidBill {
    try {
      return _myBills.firstWhere((b) => b.status == 'UNPAID');
    } catch (e) {
      return null;
    }
  }

  List<BillModel> get recentBills {
    final sorted = List<BillModel>.from(_myBills);
    sorted.sort((a, b) {
      if (a.year != b.year) return b.year.compareTo(a.year);
      return b.month.compareTo(a.month);
    });
    return sorted.take(5).toList();
  }

  Future<bool> submitPayment(String token, int billId, File file) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final ext = file.path.split('.').last.toLowerCase();
      final fileSize = await file.length();
      
      debugPrint('📤 submitPayment — billId: $billId');
      debugPrint('📁 path  : ${file.path}');
      debugPrint('📁 ext   : $ext');
      debugPrint('📁 size  : ${(fileSize / 1024).toStringAsFixed(2)} KB');
      debugPrint('📁 exists: ${await file.exists()}');

      if (token.isEmpty) {
        debugPrint('❌ token kosong');
        return false;
      }
      if (!await file.exists()) {
        debugPrint('❌ file tidak ditemukan');
        return false;
      }

      // Gunakan PaymentService untuk upload bukti pembayaran
      final result = await PaymentService().createPayment(token, billId, file);
      
      debugPrint('📤 Response: $result');

      if (result['success'] == true) {
        // Refresh data setelah upload berhasil
        await loadAllCustomerData(token);
        return true;
      } else {
        debugPrint('❌ server: ${result['message']}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ submitPayment error: $e');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ✅ loadMyBills — tidak mengatur _isLoading sendiri,
  // dikontrol sepenuhnya oleh loadAllCustomerData
  Future<void> loadMyBills(String token) async {
    try {
      _myBills = await BillService().getMyBills(token);
      debugPrint('✅ Loaded ${_myBills.length} bills');
    } catch (e) {
      debugPrint('❌ Error loading bills: $e');
      _myBills = [];
    }
  }

  // ✅ loadMyPayments — tidak mengatur _isLoading sendiri
  Future<void> loadMyPayments(String token) async {
    try {
      _myPayments = await PaymentService().getMyPayments(token);
      debugPrint('✅ Loaded ${_myPayments.length} payments');
    } catch (e) {
      debugPrint('❌ Error loading payments: $e');
      _myPayments = [];
    }
  }

  // ✅ Gunakan Future.wait agar bills dan payments
  // dimuat secara PARALEL, bukan serial — 2× lebih cepat
  Future<void> loadAllCustomerData(String token) async {
    try {
      _isLoading = true;
      notifyListeners();

      await Future.wait([
        loadMyBills(token),
        loadMyPayments(token),
      ]);
    } catch (e) {
      debugPrint('❌ Error loading all customer data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshData(String token) async {
    await loadAllCustomerData(token);
  }

  void reset() {
    _myBills = [];
    _myPayments = [];
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, int>> getAdminStats(String token) async {
    try {
      final bills = await BillService().getBills(token);
      final payments = await PaymentService().getPayments(token);
      return {
        'totalCustomers': 0,
        'pendingVerifications': payments.where((p) => !p.verified).length,
        'totalServices': 0,
      };
    } catch (e) {
      debugPrint('Error getting admin stats: $e');
      return {
        'totalCustomers': 0,
        'pendingVerifications': 0,
        'totalServices': 0,
      };
    }
  }
}