class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.durationMin,
    required this.basePrice,
    required this.priceMin,
    required this.priceMax,
    required this.active,
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final int durationMin;
  final double basePrice;
  final double priceMin;
  final double priceMax;
  final bool active;

  factory ServiceItem.fromMap(String id, Map<String, dynamic> map) {
    return ServiceItem(
      id: id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      durationMin: map['durationMin'] as int? ?? 40,
      basePrice: (map['basePrice'] as num?)?.toDouble() ?? 0,
      priceMin: (map['priceMin'] as num?)?.toDouble() ?? 0,
      priceMax: (map['priceMax'] as num?)?.toDouble() ?? 0,
      active: map['active'] as bool? ?? true,
    );
  }
}
