// lib/controllers/customer_provider.dart
import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../services/customer.dart';

class CustomerProvider extends ChangeNotifier {
  List<CustomerModel> _customers = [];
  bool _isLoading = false;
  String _errorMsg = '';

  List<CustomerModel> get customers => _customers;
  bool get isLoading => _isLoading;
  String get errorMsg => _errorMsg;

  Future<void> loadCustomers(String token) async {
    _isLoading = true; 
    _errorMsg = ''; 
    notifyListeners();
    _customers = await CustomerService().getCustomers(token);
    _isLoading = false; 
    notifyListeners();
  }

  Future<Map<String, dynamic>> addCustomer(
      String token, Map<String, dynamic> data) async {
    final result = await CustomerService().insertCustomer(token, data);
    if (result['success'] == true) await loadCustomers(token);
    return result;
  }

  Future<Map<String, dynamic>> editCustomer(
      String token, int id, Map<String, dynamic> data) async {
    final result = await CustomerService().updateCustomer(token, id, data);
    if (result['success'] == true) await loadCustomers(token);
    return result;
  }

  // ✅ Perbaiki: Ubah hapusCustomer menjadi deleteCustomer
  Future<Map<String, dynamic>> deleteCustomer(String token, int id) async {
    final result = await CustomerService().deleteCustomer(token, id);
    if (result['success'] == true) await loadCustomers(token);
    return result;
  }
}