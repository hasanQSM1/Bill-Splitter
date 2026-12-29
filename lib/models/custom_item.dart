class CustomItem {
  final String id;
  final String name;
  final double amount;

  const CustomItem({
    required this.id,
    required this.name,
    required this.amount,
  });

  CustomItem copyWith({
    String? id,
    String? name,
    double? amount,
  }) {
    return CustomItem(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amount': amount,
  };

  factory CustomItem.fromJson(Map<String, dynamic> json) {
    return CustomItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      amount: (json['amount'] as num? ?? 0).toDouble(),
    );
  }
}