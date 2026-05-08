import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:latlong2/latlong.dart';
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
      name: 'Distance Canteen',
      canteen: 'Distance Canteen',
      email: 'canteen1@foodapp.com',
      lat: 32.721418,
      lon: 74.871242,
    ),
    Vendor(
      id: 'canteen2',
      name: 'Main Gate Canteen',
      canteen: 'Main Gate Canteen',
      email: 'canteen2@foodapp.com',
      lat: 32.715686,
      lon: 74.867812,
    ),
    Vendor(
      id: 'canteen3',
      name: 'Gossip Corner',
      canteen: 'Gossip Corner',
      email: 'canteen3@foodapp.com',
      lat: 32.720087,
      lon: 74.866654,
    ),
    Vendor(
      id: 'canteen4',
      name: 'Nescafe',
      canteen: 'Nescafe',
      email: 'canteen4@foodapp.com',
      lat: 32.719744,
      lon: 74.868407,
    ),
  ];

  final Map<String, Map<String, int>> _inventory = {};
  final Map<String, List<String>> _customerNotifications = {};
  final Map<String, List<String>> _vendorNotifications = {};
  final Map<String, List<String>> _deliveryAgentNotifications = {};
  final List<VendorOrder> _orders = [];
  LatLng userLocation = LatLng(32.7266, 74.8570); // Default to Jammu University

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

  void removeVendorMenuItem(String vendorId, String itemName) {
    final vendor = vendorById(vendorId);
    if (vendor != null) {
      vendor.menu = vendor.menu.where((item) => item.name != itemName).toList();
      _inventory[vendorId]?.remove(itemName);
      notifyListeners();
    }
  }

  Future<void> fetchFoods(String vendorId) async {
    try {
      final vendor = vendorById(vendorId);
      if (vendor == null) return;

      final response = await SupabaseService.getFoods(vendor.canteen);
      final foods = response.map((item) => FoodItem.fromJson(item)).toList();
      vendor.menu = foods;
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

  List<String> notificationsForDeliveryAgent(String email) {
    return List.unmodifiable(_deliveryAgentNotifications[email] ?? []);
  }

  int customerNotificationCount(String email) {
    return _customerNotifications[email]?.length ?? 0;
  }

  void clearCustomerNotifications(String email) {
    if (_customerNotifications.containsKey(email)) {
      _customerNotifications.remove(email);
      notifyListeners();
    }
  }

  void clearDeliveryAgentNotifications(String email) {
    if (_deliveryAgentNotifications.containsKey(email)) {
      _deliveryAgentNotifications.remove(email);
      notifyListeners();
    }
  }

  void _notifyCustomer(String email, String message) {
    _customerNotifications.putIfAbsent(email, () => []).insert(0, message);
    notifyListeners();
  }

  void _notifyVendor(String vendorId, String message) {
    _vendorNotifications.putIfAbsent(vendorId, () => []).insert(0, message);
    notifyListeners();
  }

  void _notifyDeliveryAgent(String email, String message) {
    _deliveryAgentNotifications.putIfAbsent(email, () => []).insert(0, message);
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
    _notifyDeliveryAgent(agentEmail,
        'New delivery request available: order ${order.id} from ${order.vendorName}. Please accept if you can deliver.');
    _notifyVendor(order.vendorId, 'Order ${order.id} is now awaiting delivery agent assignment.');
    notifyListeners();
  }

  void deliveryAgentAccept(String orderId, String agentEmail) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.deliveryAgentEmail = agentEmail;
    order.status = 'out_for_delivery';
    _notifyCustomer(order.customerEmail,
        'Your order ${order.id} is out for delivery with $agentEmail.');
    _notifyVendor(order.vendorId, 'Delivery agent $agentEmail accepted order ${order.id}.');
    _notifyDeliveryAgent(agentEmail,
        'You accepted order ${order.id}. Please deliver it to ${order.customerEmail}.');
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

  /// Calculate distance between two geographic points using Haversine formula
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  /// Get all vendors sorted by distance from a given location
  List<Vendor> getVendorsSortedByDistance(double userLat, double userLon) {
    final sortedVendors = List<Vendor>.from(_vendors);
    sortedVendors.sort((a, b) {
      final distA = calculateDistance(userLat, userLon, a.lat, a.lon);
      final distB = calculateDistance(userLat, userLon, b.lat, b.lon);
      return distA.compareTo(distB);
    });
    return sortedVendors;
  }

  /// Recommend nearest vendor for a customer location
  Vendor? recommendNearestVendor(double userLat, double userLon) {
    if (_vendors.isEmpty) return null;
    final sorted = getVendorsSortedByDistance(userLat, userLon);
    return sorted.first;
  }

  /// Get optimized delivery route with distance info
  Map<String, dynamic> getOptimizedDeliveryRoute(String orderId, double agentLat, double agentLon) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    final vendor = vendorById(order.vendorId);
    if (vendor == null) return {};
    
    final distanceToVendor = calculateDistance(agentLat, agentLon, vendor.lat, vendor.lon);
    return {
      'orderId': orderId,
      'vendorName': vendor.canteen,
      'vendorLat': vendor.lat,
      'vendorLon': vendor.lon,
      'distanceToVendorKm': distanceToVendor,
      'directionsUrl': 'https://www.google.com/maps/dir/?api=1&destination=${vendor.lat},${vendor.lon}&travelmode=driving',
    };
  }
}
