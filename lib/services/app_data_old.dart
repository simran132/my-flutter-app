import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/food_item.dart';
import '../services/supabase_service.dart';

class Vendor {
  final String id;
  final String name;
  final String canteen;
  final String email;
  final double lat;
  final double lon;
  List<FoodItem> menu;

  Vendor({
    required this.id,
    required this.name,
    required this.canteen,
    required this.email,
    required this.lat,
    required this.lon,
    this.menu = const [],
  });
}

class VendorOrder {
  final String id;
  final String vendorId;
  final String vendorName;
  final String customerEmail;
  final List<FoodItem> items;
  final double total;
  final DateTime createdAt;
  String status;
  String deliveryAgentEmail;
  String customerAddress;

  VendorOrder({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.customerEmail,
    required this.items,
    required this.total,
    required this.createdAt,
    this.status = 'pending_vendor',
    this.deliveryAgentEmail = '',
    this.customerAddress = 'University Campus',
  });
}

class AppData extends ChangeNotifier {
  final List<Vendor> _vendors = [
    Vendor(
      id: 'canteen1',
      name: 'Canteen 1',
      canteen: 'Canteen 1',
      email: 'canteen1@foodapp.com',
      lat: 32.721418,
      lon: 74.871242,
    ),
    Vendor(
      id: 'canteen2',
      name: 'Canteen 2',
      canteen: 'Canteen 2',
      email: 'canteen2@foodapp.com',
      lat: 32.715686,
      lon: 74.867812,
    ),
    Vendor(
      id: 'canteen3',
      name: 'Canteen 3',
      canteen: 'Canteen 3',
      email: 'canteen3@foodapp.com',
      lat: 32.720087,
      lon: 74.866654,
    ),
    Vendor(
      id: 'canteen4',
      name: 'Canteen 4',
      canteen: 'Canteen 4',
      email: 'canteen4@foodapp.com',
      lat: 32.719744,
      lon: 74.868407,
    ),
  ];

  final Map<String, Map<String, int>> _inventory = {};
  final Map<String, List<String>> _customerNotifications = {};
  final Map<String, List<String>> _vendorNotifications = {};
  final List<VendorOrder> _orders = [];

  List<Vendor> get vendors => List.unmodifiable(_vendors);
  List<VendorOrder> get orders => List.unmodifiable(_orders);

  Vendor? vendorById(String id) =>
      _vendors.firstWhere((vendor) => vendor.id == id, orElse: () => _vendors.first);

  List<FoodItem> menuForVendor(String vendorId) {
    final vendor = vendorById(vendorId);
    return vendor?.menu ?? [];
  }

  Map<String, int> inventoryForVendor(String vendorId) {
    return Map.unmodifiable(_inventory[vendorId] ?? {});
  }

  void adjustInventory(String vendorId, String itemName, int delta) {
    final inventory = _inventory[vendorId];
    if (inventory != null) {
      inventory[itemName] = max(0, (inventory[itemName] ?? 0) + delta);
      notifyListeners();
    }
  }

  void addVendorMenuItem(String vendorId, FoodItem item) {
    final vendor = vendorById(vendorId);
    if (vendor != null) {
      vendor.menu = [...vendor.menu, item];
      _inventory[vendorId] ??= {};
      _inventory[vendorId]![item.name] = 20;
      notifyListeners();
    }
  }

  Future<void> fetchFoods(String canteenId) async {
    try {
      final response = await SupabaseService.getFoods(canteenId);
      final foods = response.map((item) => FoodItem.fromJson(item)).toList();
      final vendor = vendorById(canteenId);
      if (vendor != null) {
        vendor.menu = foods;
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching foods from Supabase: $e");
    }
  }

  // --- New method for VendorScreen ---
  List<VendorOrder> ordersForVendor(String vendorId) {
    return _orders.where((order) => order.vendorId == vendorId).toList();
  }

  void placeOrder({
    required String vendorId,
    required String vendorName,
    required String customerEmail,
    required List<FoodItem> items,
    required double total,
  }) {
    final order = VendorOrder(
      id: const Uuid().v4(),
      vendorId: vendorId,
      vendorName: vendorName,
      customerEmail: customerEmail,
      items: List.from(items),
      total: total,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, order);
    _notifyVendor(vendorId, 'New order ${order.id} received from $customerEmail.');
    _notifyCustomer(customerEmail, 'Your order ${order.id} has been placed and is waiting for vendor confirmation.');
    _decrementInventory(vendorId, items);
    notifyListeners();
  }

  void _decrementInventory(String vendorId, List<FoodItem> items) {
    for (final item in items) {
      adjustInventory(vendorId, item.name, -1);
    }
  }

  List<String> notificationsForCustomer(String email) {
    return List.unmodifiable(_customerNotifications[email] ?? []);
  }

  List<String> notificationsForVendor(String vendorId) {
    return List.unmodifiable(_vendorNotifications[vendorId] ?? []);
  }

  void _notifyCustomer(String email, String message) {
    _customerNotifications.putIfAbsent(email, () => []).insert(0, message);
    notifyListeners();
  }

  void _notifyVendor(String vendorId, String message) {
    _vendorNotifications.putIfAbsent(vendorId, () => []).insert(0, message);
    notifyListeners();
  }

  void vendorAcceptOrder(String id) {
    final order = _orders.firstWhere((o) => o.id == id);
    order.status = 'accepted_by_vendor';
    _notifyCustomer(order.customerEmail,
        'Your order ${order.id} has been accepted by ${order.vendorName}.');
    _notifyVendor(order.vendorId, 'Order ${order.id} is now awaiting a delivery agent.');
    notifyListeners();
  }

  void vendorRejectOrder(String id) {
    final order = _orders.firstWhere((o) => o.id == id);
    order.status = 'rejected_by_vendor';
    _notifyCustomer(order.customerEmail,
        'Your order ${order.id} was rejected by ${order.vendorName}. Please try another canteen.');
    notifyListeners();
  }

  // --- Delivery ---
  void assignDeliveryToAgent(String orderId, String agentEmail) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.deliveryAgentEmail = agentEmail;
    order.status = 'delivery_requested';
    _notifyCustomer(order.customerEmail,
        'Delivery request for order ${order.id} has been sent to $agentEmail.');
    notifyListeners();
  }

  void deliveryAgentAccept(String orderId, String agentEmail) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.deliveryAgentEmail = agentEmail;
    order.status = 'out_for_delivery';
    _notifyCustomer(order.customerEmail,
        'Your order ${order.id} is out for delivery with $agentEmail.');
    _notifyVendor(order.vendorId, 'Delivery agent $agentEmail accepted order ${order.id}.');
    notifyListeners();
  }

  void deliveryAgentReject(String orderId, String agentEmail) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.status = 'delivery_rejected';
    order.deliveryAgentEmail = '';
    _notifyVendor(order.vendorId,
        'Delivery agent $agentEmail rejected order ${order.id}. The request is back in queue.');
    notifyListeners();
  }

  void markDelivered(String orderId) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.status = 'delivered';
    _notifyCustomer(order.customerEmail, 'Your order ${order.id} has been delivered. Enjoy!');
    notifyListeners();
  }

  double revenueForVendor(String vendorId) {
    return _orders
        .where((order) => order.vendorId == vendorId && order.status != 'rejected_by_vendor')
        .fold(0.0, (sum, order) => sum + order.total);
  }

  int pendingOrdersForVendor(String vendorId) {
    return _orders
        .where((order) =>
            order.vendorId == vendorId &&
            order.status == 'pending_vendor')
        .length;
  }

  String demandPredictionForVendor(String vendorId) {
    final counts = <String, int>{};
    for (final order in _orders.where((order) =>
        order.vendorId == vendorId &&
        order.status != 'rejected_by_vendor')) {
      for (final item in order.items) {
        counts[item.name] = (counts[item.name] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return 'No trend data yet';
    final best = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return '${best.first.key} likely to sell next';
  }

  String optimizeRouteForOrder(String orderId) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    final vendor = vendorById(order.vendorId);
    return 'https://www.google.com/maps/dir/?api=1&destination=${vendor?.lat},${vendor?.lon}&travelmode=driving';
  }
}