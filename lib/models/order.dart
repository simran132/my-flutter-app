import 'dart:convert';
import 'food_item.dart';

class Order {
  final String id;
  final List<FoodItem> items;
  final double total;
  final DateTime placedAt;
  final String status;
  final String userId; // required
  final String vendorId;
  final String vendorName;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.placedAt,
    required this.userId,
    required this.vendorId,
    required this.vendorName,
    this.status = 'Placed',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((e) => e.toJson()).toList(),
        'total': total,
        'placedAt': placedAt.toIso8601String(),
        'status': status,
        'userId': userId,
        'vendorId': vendorId,
        'vendorName': vendorName,
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>)
        .map((e) => FoodItem.fromJson(e))
        .toList();
    return Order(
      id: json['id'],
      items: items,
      total: (json['total'] as num).toDouble(),
      placedAt: DateTime.parse(json['placedAt']),
      status: json['status'] ?? 'Placed',
      userId: json['userId'],
      vendorId: json['vendorId'] ?? '',
      vendorName: json['vendorName'] ?? '',
    );
  }

  static List<Order> listFromJson(String src) {
    final arr = json.decode(src) as List<dynamic>;
    return arr.map((e) => Order.fromJson(e)).toList();
  }

  static String listToJson(List<Order> orders) =>
      json.encode(orders.map((o) => o.toJson()).toList());
}