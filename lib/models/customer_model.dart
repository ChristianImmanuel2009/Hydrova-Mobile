// models/customer_model.dart
import 'service_model.dart';

class CustomerModel {
  final int id;
  final String username;
  final int nomorPelanggan;
  final String address;
  final int serviceId;
  final String name;
  final String phone;
  final String role;
  final ServiceModel? service;

  CustomerModel({
    required this.id,
    required this.username,
    required this.nomorPelanggan,
    required this.address,
    required this.serviceId,
    required this.name,
    required this.phone,
    this.role = 'CUSTOMER',
    this.service,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      nomorPelanggan: int.tryParse(json['nomor_pelanggan']?.toString() ?? json['customer_number']?.toString() ?? '0') ?? 0,
      address: json['address'] ?? '',
      serviceId: int.tryParse(json['service_id']?.toString() ?? '0') ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'CUSTOMER',
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nomor_pelanggan': nomorPelanggan.toString(),
      'customer_number': nomorPelanggan.toString(),
      'address': address,
      'service_id': serviceId,
      'name': name,
      'phone': phone,
      'role': role,
      'service': service?.toJson(),
    };
  }
}
