// lib/controllers/service_provider.dart
import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../services/service.dart';

class ServiceProvider extends ChangeNotifier {
  List<ServiceModel> _services = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<ServiceModel> get services => _services;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> loadServices(String token) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    _services = await ServiceService().getServices(token);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addService(String token, Map<String, dynamic> data) async {
    final ok = await ServiceService().insertService(token, data);
    if (ok) await loadServices(token);
    return ok;
  }

  Future<bool> editService(
      String token, int id, Map<String, dynamic> data) async {
    final ok = await ServiceService().updateService(token, id, data);
    if (ok) await loadServices(token);
    return ok;
  }

  // ✅ Perbaiki: Ubah hapusService menjadi deleteService
  Future<bool> deleteService(String token, int id) async {
    final ok = await ServiceService().deleteService(token, id);
    if (ok) await loadServices(token);
    return ok;
  }
}