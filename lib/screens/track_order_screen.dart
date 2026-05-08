import 'package:flutter/material.dart';
import '../services/ai_assistant.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/app_data.dart';

class TrackOrderScreen extends StatefulWidget {
  final VendorOrder? order;
  const TrackOrderScreen({super.key, this.order});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  // Placeholder delivery coordinates (for display only)
  final double _lat = 28.6139;
  final double _lon = 77.2090;

  final TextEditingController _aiController = TextEditingController();
  final List<String> _aiMessages = [];

  @override
  void dispose() {
    _aiController.dispose();
    super.dispose();
  }

  void _sendAi() {
    final q = _aiController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _aiMessages.add('You: $q');
      final cart = context.read<CartProvider>();
      final response = AiAssistant.reply(q, cart.items, cart.orders);
      _aiMessages.add('Assistant: $response');
      _aiController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final order = widget.order;

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Track Order')),
        body: const Center(child: Text('No order available to track.')),
      );
    }

    String distanceInfo = 'Distance info unavailable';
    final vendor = appData.vendorById(order.vendorId);
    if (vendor != null) {
      final distance = appData.calculateDistance(_lat, _lon, vendor.lat, vendor.lon);
      distanceInfo = 'Distance to ${vendor.canteen}: ${distance.toStringAsFixed(2)} km';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.map, size: 60, color: Colors.green),
                    const SizedBox(height: 16),
                    Text(
                      'Tracking details for ${vendor?.canteen ?? order.vendorName}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text('Order status: ${order.status}'),
                    const SizedBox(height: 8),
                    Text('Delivery address: ${order.customerAddress}'),
                    const SizedBox(height: 8),
                    Text(distanceInfo),
                    const SizedBox(height: 8),
                    const Text(
                      'Estimated arrival: 25 mins',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order status: ${order.status}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Vendor: ${vendor?.canteen ?? order.vendorName}', style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 12),
                      const Text('Items in order:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: order.items.length,
                          itemBuilder: (context, index) {
                            final item = order.items[index];
                            return Container(
                              width: 140,
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(color: Colors.black12, blurRadius: 4),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: item.image.isEmpty
                                        ? const Icon(Icons.fastfood, size: 40)
                                        : Image.network(
                                            item.image,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 40),
                                          ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text('₹${item.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _aiController,
                          decoration: const InputDecoration(
                            hintText: 'Ask assistant about your order...',
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _sendAi,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _aiMessages.length,
                    itemBuilder: (_, i) => ListTile(title: Text(_aiMessages[i])),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 