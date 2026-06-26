// lib/controllers/bill_provider.dart
//
// ✅ FIX Bug #3: Tambahkan try-catch di loadBills agar _isLoading tidak
// terjebak di 'true' selamanya ketika terjadi exception (network error,
// token expired, dll). Tanpa ini, spinner tampil selamanya & list tagihan
// tidak pernah muncul.

import 'package:flutter/material.dart';
import '../models/bill_model.dart';
import '../services/bill.dart';
import '../services/payment.dart';

class BillProvider extends ChangeNotifier {
  List<BillModel> _bills = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BillModel> get bills => _bills;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get pendingCount => _bills.where((b) => b.status == 'PENDING').length;
  int get unpaidCount  => _bills.where((b) => b.status == 'UNPAID').length;
  int get verifiedCount => _bills.where((b) => b.status == 'VERIFIED').length;

  // ✅ FIX Bug #3: Seluruh body dibungkus try-catch-finally.
  // finally memastikan _isLoading selalu di-reset ke false, bahkan
  // ketika exception dilempar oleh BillService().getBills().
  Future<void> loadBills(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bills = await BillService().getBills(token);
    } catch (e) {
      debugPrint('❌ Error loading bills: $e');
      _errorMessage = 'Gagal memuat data tagihan. Coba lagi.';
      _bills = [];
    } finally {
      // ✅ Selalu dieksekusi — _isLoading tidak akan stuck di true
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addBill(
      String token, Map<String, dynamic> data) async {
    try {
      final result = await BillService().insertBill(token, data);
      if (result['success'] == true) await loadBills(token);
      return result;
    } catch (e) {
      debugPrint('❌ Error adding bill: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ✅ ADDED: createBill — dipanggil dari _AddBillSheet di admin_bill.dart.
  // Menerima parameter individual (bukan raw Map) agar type-safe dan
  // konsisten dengan field payload POST /bills.
  Future<Map<String, dynamic>> createBill({
    required String token,
    required int customerId,
    required int month,
    required int year,
    required String measurementNumber,
    required double usageValue,
  }) async {
    try {
      final result = await BillService().insertBill(token, {
        'customer_id': customerId,
        'month': month,
        'year': year,
        'measurement_number': measurementNumber,
        'usage_value': usageValue,
      });
      if (result['success'] == true) await loadBills(token);
      return result;
    } catch (e) {
      debugPrint('❌ Error creating bill: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> editBill(
      String token, int id, Map<String, dynamic> data) async {
    try {
      final result = await BillService().updateBill(token, id, data);
      if (result['success'] == true) await loadBills(token);
      return result;
    } catch (e) {
      debugPrint('❌ Error editing bill: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteBill(String token, int id) async {
    try {
      final result = await BillService().hapusBill(token, id);
      if (result['success'] == true) await loadBills(token);
      return result;
    } catch (e) {
      debugPrint('❌ Error deleting bill: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<bool> acceptPayment(String token, int paymentId) async {
    try {
      debugPrint('📤 Verifying payment: $paymentId');
      final result = await PaymentService().acceptPayment(token, paymentId);
      
      debugPrint('📤 Response: $result');
      
      if (result['success'] == true) {
        debugPrint('✅ Payment verified successfully');
        await loadBills(token);
        return true;
      } else {
        debugPrint('❌ Verification failed: ${result['message']}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error accepting payment: $e');
      return false;
    }
  }

  Future<bool> rejectPayment(String token, int paymentId) async {
    try {
      debugPrint('📤 Rejecting payment: $paymentId');
      final result = await PaymentService().rejectPayment(token, paymentId);
      
      debugPrint('📤 Response: $result');
      
      if (result['success'] == true) {
        debugPrint('✅ Payment rejected successfully');
        await loadBills(token);
        return true;
      } else {
        debugPrint('❌ Rejection failed: ${result['message']}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error rejecting payment: $e');
      return false;
    }
  }

  void reset() {
    _bills = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}