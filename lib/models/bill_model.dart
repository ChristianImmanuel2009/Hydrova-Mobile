import 'customer_model.dart';
import 'service_model.dart';

class BillModel {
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
  final PaymentInfo? payments;

  const BillModel({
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

  // ─────────────────────────────────────────────────────────────
  // ✅ FIX Bug #2: Getter status — logika sama dengan BillView.status
  // REJECTED dicek SEBELUM PENDING agar tidak tertutupi.
  // ─────────────────────────────────────────────────────────────
  String get status {
    if (paid && payments?.verified == true) return 'VERIFIED';
    if (payments != null && payments!.rejected == true) return 'REJECTED';
    if (payments != null && payments!.verified == false) return 'PENDING';
    return 'UNPAID';
  }

  // ✅ FIX Bug #4: Hitung totalPrice dari usage × harga service (sama dengan BillView)
  double get totalPrice {
    if (service != null && service!.price > 0) {
      return usageValue * service!.price;
    }
    return price;
  }

  // ✅ Getter bulan dalam bahasa Indonesia (full)
  String get monthName {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return month >= 1 && month <= 12 ? months[month] : month.toString();
  }

  // ✅ Getter bulan singkat
  String get monthNameShort {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return month >= 1 && month <= 12 ? months[month] : month.toString();
  }

  // ✅ Alias untuk paymentId (dipakai di BillProvider.acceptPayment / rejectPayment)
  int? get paymentId => payments?.id;

  // ─────────────────────────────────────────────────────────────
  // Factory fromJson — ambil nested customer, service, payments
  // ─────────────────────────────────────────────────────────────
  factory BillModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return BillModel(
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
          ? PaymentInfo.fromJson(data['payments'])
          : null,
    );
  }

  get customerName => null;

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

// ─────────────────────────────────────────────────────────────
// PaymentInfo — embedded di BillModel (setara PaymentSummary di BillView)
// ─────────────────────────────────────────────────────────────
class PaymentInfo {
  final int id;
  final int billId;
  final DateTime paymentDate;
  final bool? verified;
  final bool? rejected;
  final double totalAmount;
  final String paymentProof;

  const PaymentInfo({
    required this.id,
    required this.billId,
    required this.paymentDate,
    this.verified,
    this.rejected,
    required this.totalAmount,
    required this.paymentProof,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) => PaymentInfo(
        id: json['id'] ?? 0,
        billId: json['bill_id'] ?? 0,
        paymentDate:
            DateTime.tryParse(json['payment_date'] ?? '') ?? DateTime.now(),
        verified: json['verified'],
        rejected: json['rejected'],
        totalAmount: (json['total_amount'] ?? 0).toDouble(),
        paymentProof: json['payment_proof'] ?? json['file'] ?? '',
      );
}