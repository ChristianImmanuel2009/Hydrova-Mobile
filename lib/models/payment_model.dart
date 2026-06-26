// lib/models/payment_model.dart
import 'bill_model.dart';

class PaymentModel {
  final int id;
  final int billId;
  final bool verified;
  final double totalAmount;
  final String paymentProof;
  final DateTime paymentDate;
  final String? ownerToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BillModel? bill;

  PaymentModel({
    required this.id,
    required this.billId,
    required this.verified,
    required this.totalAmount,
    required this.paymentProof,
    required this.paymentDate,
    this.ownerToken,
    this.createdAt,
    this.updatedAt,
    this.bill,
  });

  String get status {
    if (verified) return 'VERIFIED';
    return 'PENDING';
  }

  String get paymentProofUrl {
    if (paymentProof.isEmpty) return '';
    return 'https://learn.smktelkom-mlg.sch.id/pdam/payment-proof/$paymentProof';
  }

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return PaymentModel(
      id: data['id'] ?? 0,
      billId: data['bill_id'] ?? 0,
      verified: data['verified'] ?? false,
      totalAmount: double.tryParse(data['total_amount']?.toString() ?? '0') ?? 0.0,
      paymentProof: data['payment_proof'] ?? '',
      paymentDate: DateTime.tryParse(data['payment_date'] ?? '') ?? DateTime.now(),
      ownerToken: data['owner_token'],
      createdAt: DateTime.tryParse(data['createdAt'] ?? ''),
      updatedAt: DateTime.tryParse(data['updatedAt'] ?? ''),
      bill: data['bill'] != null ? BillModel.fromJson(data['bill']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bill_id': billId,
    'verified': verified,
    'total_amount': totalAmount,
    'payment_proof': paymentProof,
    'payment_date': paymentDate.toIso8601String(),
    'owner_token': ownerToken,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'bill': bill?.toJson(),
  };
}