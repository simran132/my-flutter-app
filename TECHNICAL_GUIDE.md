# Technical Implementation Guide

## 🔧 Distance Calculation Implementation

### Haversine Formula
Located in: `lib/services/app_data.dart`

```dart
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const p = 0.017453292519943295; // Math.PI / 180
  final a = 0.5 -
      cos((lat2 - lat1) * p) / 2 +
      cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
  return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
}
```

**Returns**: Distance in kilometers

### GPS Coordinates of Canteens

```dart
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
```

---

## 📍 Canteen List Screen - Distance Optimization

**File**: `lib/screens/canteen_list_screen.dart`

### Key Features:
1. **Real-time Location Streaming**
   - Uses `Geolocator.getPositionStream()` with 5m filter
   - Updates distances as user moves

2. **Nearest Vendor Detection**
   ```dart
   _nearestVendorId = appData.vendors
       .where((vendor) => _distances[vendor.id] != null)
       .fold<String?>(null, (current, vendor) {
         if (current == null) return vendor.id;
         if ((_distances[vendor.id] ?? double.infinity) <
             (_distances[current] ?? double.infinity)) {
           return vendor.id;
         }
         return current;
       });
   ```

3. **GPS Accuracy Indicator**
   - Green: ≤20m (Excellent)
   - Orange: ≤100m (Good)
   - Red: >100m (Fair)

4. **Vendor Sorting**
   - All vendors sorted by distance automatically
   - Nearest vendor shown first with "Recommended" badge

---

## 🏪 Vendor Screen - Order Assignment

**File**: `lib/screens/vendor_screen.dart`

### Order Status Flow:
```
pending_vendor (Vendor sees new order)
    ↓ (Vendor clicks Accept)
accepted_by_vendor (Awaiting delivery assignment)
    ↓ (Vendor assigns agent)
delivery_requested (Agent sees request)
    ↓ (Agent accepts)
out_for_delivery (Customer notified)
    ↓ (Agent delivers)
delivered (Order complete)
```

### Delivery Agent Assignment:
```dart
Future<void> _showAssignAgentDialog(AppData appData, String orderId) async {
  String agentEmail = '';
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Assign Delivery Agent'),
        content: TextField(
          onChanged: (value) => agentEmail = value,
          decoration: const InputDecoration(
            labelText: 'Delivery Agent Email',
            hintText: 'agent@example.com',
          ),
        ),
        // ... actions
      );
    },
  );
}
```

---

## 🚗 Delivery Screen - Real-time Order Management

**File**: `lib/screens/delivery_screen.dart`

### Three Order Lists:

#### 1. Available Delivery Requests
```dart
final availableOrders = appData.orders.where((order) {
  return order.status == 'delivery_requested' &&
      (order.deliveryAgentEmail.isEmpty || order.deliveryAgentEmail == agentEmail);
}).toList();
```

#### 2. Active Deliveries
```dart
final activeOrders = appData.orders.where((order) {
  return order.deliveryAgentEmail == agentEmail && 
         order.status == 'out_for_delivery';
}).toList();
```

#### 3. Completed Deliveries
```dart
final deliveredOrders = appData.orders.where((order) {
  return order.deliveryAgentEmail == agentEmail && 
         order.status == 'delivered';
}).toList();
```

---

## 📊 Track Order Screen - Distance Display

**File**: `lib/screens/track_order_screen.dart`

### Distance Calculation on Map:
```dart
@override
Widget build(BuildContext context) {
  final appData = context.watch<AppData>();
  final cart = context.watch<CartProvider>();
  final latestOrder = cart.orders.isNotEmpty ? cart.orders.first : null;

  String distanceInfo = 'Distance info unavailable';
  if (latestOrder != null) {
    final vendor = appData.vendorById(latestOrder.vendorId);
    if (vendor != null) {
      final distance = appData.calculateDistance(_lat, _lon, vendor.lat, vendor.lon);
      distanceInfo = 'Distance to ${vendor.canteen}: ${distance.toStringAsFixed(2)} km';
    }
  }
  // Display distanceInfo on map
}
```

---

## 🔔 Notification System

**Location**: `lib/services/app_data.dart`

### Notification Types:

#### Customer Notifications
```dart
void _notifyCustomer(String email, String message) {
  _customerNotifications.putIfAbsent(email, () => []).insert(0, message);
  notifyListeners();
}
```

**Examples:**
- "Your order has been placed and is waiting for vendor confirmation"
- "Your order has been accepted by [Vendor]"
- "Delivery request has been sent to [Agent]"
- "Your order is out for delivery"
- "Your order has been delivered"

#### Vendor Notifications
```dart
void _notifyVendor(String vendorId, String message) {
  _vendorNotifications.putIfAbsent(vendorId, () => []).insert(0, message);
  notifyListeners();
}
```

**Examples:**
- "New order received from [Customer]"
- "Order is awaiting a delivery agent"
- "Delivery agent [Agent] rejected order"

---

## 🗺️ Navigation Integration

### Google Maps Directions URL Format:
```dart
String optimizeRouteForOrder(String orderId) {
  final order = _orders.firstWhere((o) => o.id == orderId);
  final vendor = vendorById(order.vendorId);
  return 'https://www.google.com/maps/dir/?api=1&destination=${vendor?.lat},${vendor?.lon}&travelmode=driving';
}
```

### Usage in Canteen List:
```dart
Future<void> _openDirections(double lat, double lon) async {
  final url = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=walking',
  );
  await launchUrl(url);
}
```

---

## 💾 State Management - AppData Provider

**Location**: `lib/services/app_data.dart`

### Core Getters:
```dart
List<Vendor> get vendors => List.unmodifiable(_vendors);
List<VendorOrder> get orders => List.unmodifiable(_orders);
```

### Order Operations:
```dart
void placeOrder({
  required String vendorId,
  required String vendorName,
  required String customerEmail,
  required List<FoodItem> items,
  required double total,
})

void vendorAcceptOrder(String id)
void vendorRejectOrder(String id)
void assignDeliveryToAgent(String orderId, String agentEmail)
void deliveryAgentAccept(String orderId, String agentEmail)
void deliveryAgentReject(String orderId, String agentEmail)
void markDelivered(String orderId)
```

---

## 🧪 Testing Scenarios

### Scenario 1: Full Order Flow
1. **Customer**: Login as customer
2. Navigate to "Canteens & Directions"
3. Observe nearest canteen recommended
4. Click on canteen, add items, checkout
5. Track order - see distance display

### Scenario 2: Vendor Operations
1. **Vendor**: Login with role "Vendor"
2. See incoming orders
3. Accept an order
4. Assign to delivery agent (e.g., "agent@foodapp.com")
5. See status update

### Scenario 3: Delivery Agent Operations
1. **Delivery Agent**: Login with role "Delivery Agent"
2. See available delivery requests
3. Accept a delivery
4. See "Active Deliveries" section
5. Mark as delivered
6. See in "Completed Deliveries"

---

## 🔐 Authentication Test Accounts

### Sample Credentials:
```
Customer:
Email: customer@foodapp.com
Password: password123
Role: customer

Vendor:
Email: vendor1@foodapp.com
Password: password123
Role: vendor

Delivery Agent:
Email: agent@foodapp.com
Password: password123
Role: delivery
```

---

## 📦 Dependencies Used

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.5.6
  provider: ^6.0.5
  geolocator: ^14.0.2
  url_launcher: ^6.1.10
  uuid: ^4.0.1
  shared_preferences: ^2.1.1
```

---

## 🐛 Debugging Tips

### View All Vendors:
```dart
final appData = context.read<AppData>();
print(appData.vendors.map((v) => '${v.canteen}: ${v.lat}, ${v.lon}').toList());
```

### Check Order Status:
```dart
final appData = context.read<AppData>();
appData.orders.forEach((order) {
  print('Order: ${order.id}, Status: ${order.status}, Vendor: ${order.vendorName}');
});
```

### GPS Location Debug:
```dart
final pos = await Geolocator.getCurrentPosition();
print('Current location: ${pos.latitude}, ${pos.longitude}');
print('Accuracy: ${pos.accuracy}m');
```

---

## ✅ Production Checklist

- [x] All three roles integrated
- [x] Distance calculation working
- [x] Nearest vendor recommendation implemented
- [x] Order state management centralized
- [x] Real-time notifications system
- [x] Google Maps integration
- [x] GPS accuracy feedback
- [x] No compilation errors
- [x] All functionalities preserved
- [x] Code analysis clean

