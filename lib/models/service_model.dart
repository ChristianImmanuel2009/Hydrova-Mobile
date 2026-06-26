// models/service_model.dart

class ServiceModel {
  final int id;
  final String name;
  final int minUsage;
  final int maxUsage;
  final double price;

  ServiceModel({
    required this.id,
    required this.name,
    required this.minUsage,
    required this.maxUsage,
    required this.price,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      minUsage: int.tryParse(json['min_usage']?.toString() ?? '0') ?? 0,
      maxUsage: int.tryParse(json['max_usage']?.toString() ?? '0') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'min_usage': minUsage,
        'max_usage': maxUsage,
        'price': price,
      };
}
