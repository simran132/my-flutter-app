import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/food_item.dart';
import '../models/order.dart';

class CartProvider extends ChangeNotifier {
  final List<FoodItem> _items = [];
  String? vendorId;
  String? vendorName;

  List<FoodItem> get items => List.unmodifiable(_items);

  int get count => _items.length;

  double get total => _items.fold(0.0, (sum, item) => sum + item.price);

  bool addItem(FoodItem item,
      {required String vendorId, required String vendorName}) {
    if (_items.isNotEmpty && this.vendorId != vendorId) {
      return false;
    }
    this.vendorId = vendorId;
    this.vendorName = vendorName;
    _items.add(item);
    notifyListeners();
    return true;
  }

  void removeItem(FoodItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    vendorId = null;
    vendorName = null;
    notifyListeners();
  }

  // Orders
  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  Future<void> _loadOrders() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('orders');
    if (raw != null) {
      try {
        final list = Order.listFromJson(raw);
        _orders.clear();
        _orders.addAll(list);
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _saveOrders() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('orders', Order.listToJson(_orders));
  }

  // Place an order
  Future<void> placeOrder({
    required String userId,
    required String vendorId,
    required String vendorName,
  }) async {
    if (_items.isEmpty) return;
    final order = Order(
      id: const Uuid().v4(),
      items: List.from(_items),
      total: total,
      placedAt: DateTime.now(),
      userId: userId,
      vendorId: vendorId,
      vendorName: vendorName,
    );
    _orders.insert(0, order);
    await _saveOrders();
    clear();
    notifyListeners();
  }

  CartProvider() {
    // load orders asynchronously
    scheduleMicrotask(() => _loadOrders());
  }
}