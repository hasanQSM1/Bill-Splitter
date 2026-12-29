import 'custom_item.dart';

class SavedBill {
  final String id;
  final String title; // اسم المطعم أو الكافيه أو الفاتورة
  final double totalBill;
  final int sharedPeopleCount;
  final double remainingBill;
  final double perPersonShare;
  final List<CustomItem> customItems;
  final DateTime createdAt;

  const SavedBill({
    required this.id,
    required this.title,
    required this.totalBill,
    required this.sharedPeopleCount,
    required this.remainingBill,
    required this.perPersonShare,
    required this.customItems,
    required this.createdAt,
  });

  SavedBill copyWith({
    String? id,
    String? title,
    double? totalBill,
    int? sharedPeopleCount,
    double? remainingBill,
    double? perPersonShare,
    List<CustomItem>? customItems,
    DateTime? createdAt,
  }) {
    return SavedBill(
      id: id ?? this.id,
      title: title ?? this.title,
      totalBill: totalBill ?? this.totalBill,
      sharedPeopleCount: sharedPeopleCount ?? this.sharedPeopleCount,
      remainingBill: remainingBill ?? this.remainingBill,
      perPersonShare: perPersonShare ?? this.perPersonShare,
      customItems: customItems ?? this.customItems,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'totalBill': totalBill,
    'sharedPeopleCount': sharedPeopleCount,
    'remainingBill': remainingBill,
    'perPersonShare': perPersonShare,
    'customItems': customItems.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory SavedBill.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['customItems'] as List<dynamic>? ?? []);
    return SavedBill(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'فاتورة بدون اسم').toString(),
      totalBill: (json['totalBill'] as num? ?? 0).toDouble(),
      sharedPeopleCount: (json['sharedPeopleCount'] as num? ?? 1).toInt(),
      remainingBill: (json['remainingBill'] as num? ?? 0).toDouble(),
      perPersonShare: (json['perPersonShare'] as num? ?? 0).toDouble(),
      customItems: rawItems
          .map((e) => CustomItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}