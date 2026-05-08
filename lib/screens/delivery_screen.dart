import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_data.dart';
import 'profile_screen.dart';

class DeliveryScreen extends StatefulWidget {
  final String agentEmail;
  const DeliveryScreen({super.key, required this.agentEmail});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final agentEmail = widget.agentEmail;

    final deliveryNotifications = appData.notificationsForDeliveryAgent(agentEmail);
    final availableOrders = appData.orders.where((order) {
      return order.status == 'delivery_requested' &&
          (order.deliveryAgentEmail.isEmpty || order.deliveryAgentEmail == agentEmail);
    }).toList();

    final activeOrders = appData.orders.where((order) {
      return order.deliveryAgentEmail == agentEmail && order.status == 'out_for_delivery';
    }).toList();

    final deliveredOrders = appData.orders.where((order) {
      return order.deliveryAgentEmail == agentEmail && order.status == 'delivered';
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome Delivery Agent: $agentEmail', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            if (deliveryNotifications.isNotEmpty) ...[
              const Text('Notifications:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: deliveryNotifications
                      .map((message) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text('• $message'),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],
            const Text('Available Delivery Requests:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: availableOrders.isEmpty
                  ? const Center(child: Text('No delivery requests at the moment.'))
                  : ListView.builder(
                      itemCount: availableOrders.length,
                      itemBuilder: (context, index) {
                        final order = availableOrders[index];
                        return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${order.items.length} items • ₹${order.total.toStringAsFixed(0)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text('Customer: ${order.customerEmail}'),
                              const SizedBox(height: 4),
                              Text('Address: ${order.customerAddress}'),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        appData.deliveryAgentAccept(order.id, agentEmail);
                                      },
                                      child: const Text('Accept'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      onPressed: () {
                                        appData.deliveryAgentReject(order.id, agentEmail);
                                      },
                                      child: const Text('Reject'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                      },
                    ),
            ),
            const SizedBox(height: 16),
            const Text('My Active Deliveries:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: activeOrders.isEmpty
                  ? const Center(child: Text('No active deliveries currently.'))
                  : ListView.builder(
                      itemCount: activeOrders.length,
                      itemBuilder: (context, index) {
                        final order = activeOrders[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text('${order.items.length} items • ₹${order.total.toStringAsFixed(0)}'),
                            subtitle: Text('Customer: ${order.customerEmail}\nAddress: ${order.customerAddress}'),
                            isThreeLine: true,
                            trailing: ElevatedButton(
                              onPressed: () {
                                appData.markDelivered(order.id);
                              },
                              child: const Text('Mark Delivered'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),
            const Text('Completed Deliveries:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: deliveredOrders.isEmpty
                  ? const Center(child: Text('No completed deliveries yet.'))
                  : ListView.builder(
                      itemCount: deliveredOrders.length,
                      itemBuilder: (context, index) {
                        final order = deliveredOrders[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text('${order.items.length} items • ₹${order.total.toStringAsFixed(0)}'),
                            subtitle: Text('Delivered to: ${order.customerEmail}'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
