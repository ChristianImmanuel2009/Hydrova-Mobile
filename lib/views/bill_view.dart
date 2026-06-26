// lib/models/bill_view.dart
import '../models/customer_model.dart';
import '../models/service_model.dart';

class BillView {
  final int id;
  final int customerId;
  final int month;
  final int year;
  final String measurementNumber;
  final double usageValue;
  final double price;
  final int serviceId;
  final bool paid;
  final int? adminId;
  final CustomerModel? customer;
  final ServiceModel? service;
  final PaymentSummary? payments;

  BillView({
    required this.id,
    required this.customerId,
    required this.month,
    required this.year,
    required this.measurementNumber,
    required this.usageValue,
    required this.price,
    required this.serviceId,
    required this.paid,
    this.adminId,
    this.customer,
    this.service,
    this.payments,
  });

  // ✅ FIX Bug #5: Urutan kondisi diperbaiki — REJECTED dicek SEBELUM PENDING
  // Sebelumnya: REJECTED tidak pernah tercapai karena kondisi PENDING
  // menangkap semua kasus payments != null && verified == false (termasuk rejected)
  String get status {
    if (paid && (payments?.verified == true)) return 'VERIFIED';
    if (payments != null && payments!.rejected == true) return 'REJECTED'; // ✅ dicek duluan
    if (payments != null && payments!.verified == false) return 'PENDING';
    return 'UNPAID';
  }

  // Hitung total harga dari usage * harga service
  double get totalPrice {
    if (service != null && service!.price > 0) {
      return usageValue * service!.price;
    }
    return price;
  }

  double get usage => usageValue;
  String get nomorMeter => measurementNumber;
  int? get paymentId => payments?.id;

  String get monthName {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return month >= 1 && month <= 12 ? months[month] : month.toString();
  }

  String get monthNameShort {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return month >= 1 && month <= 12 ? months[month] : month.toString();
  }

  BillView copyWithPending() {
    return BillView(
      id: id,
      customerId: customerId,
      month: month,
      year: year,
      measurementNumber: measurementNumber,
      usageValue: usageValue,
      price: price,
      serviceId: serviceId,
      paid: paid,
      adminId: adminId,
      customer: customer,
      service: service,
      payments: payments ??
          PaymentSummary(
            id: 0,
            billId: id,
            paymentDate: DateTime.now(),
            verified: false,
            rejected: false,
            totalAmount: usageValue * (service?.price ?? price),
            paymentProof: '',
          ),
    );
  }

  factory BillView.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return BillView(
      id: data['id'] ?? 0,
      customerId: data['customer_id'] ?? 0,
      month: data['month'] ?? 0,
      year: data['year'] ?? 0,
      measurementNumber: data['measurement_number'] ?? '',
      usageValue: (data['usage_value'] ?? 0).toDouble(),
      price: (data['price'] ?? 0).toDouble(),
      serviceId: data['service_id'] ?? 0,
      paid: data['paid'] ?? false,
      adminId: data['admin_id'],
      customer: data['customer'] != null
          ? CustomerModel.fromJson(data['customer'])
          : null,
      service: data['service'] != null
          ? ServiceModel.fromJson(data['service'])
          : null,
      payments: data['payments'] != null
          ? PaymentSummary.fromJson(data['payments'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer_id': customerId,
        'month': month,
        'year': year,
        'measurement_number': measurementNumber,
        'usage_value': usageValue,
        'price': price,
        'service_id': serviceId,
        'paid': paid,
        'admin_id': adminId,
      };
}

class PaymentSummary {
  final int id;
  final int billId;
  final DateTime paymentDate;
  final bool? verified;
  final bool? rejected;
  final double totalAmount;
  final String paymentProof;

  const PaymentSummary({
    required this.id,
    required this.billId,
    required this.paymentDate,
    this.verified,
    this.rejected,
    required this.totalAmount,
    required this.paymentProof,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) => PaymentSummary(
        id: json['id'] ?? 0,
        billId: json['bill_id'] ?? 0,
        paymentDate:
            DateTime.tryParse(json['payment_date'] ?? '') ?? DateTime.now(),
        verified: json['verified'],
        rejected: json['rejected'],
        totalAmount: (json['total_amount'] ?? 0).toDouble(),
        paymentProof: json['payment_proof'] ?? '',
      );
}