import 'package:flutter/material.dart';
import 'profile_screen.dart';

class DeliveryScreen extends StatefulWidget {
  final String agentEmail;
  const DeliveryScreen({super.key, required this.agentEmail});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  // Mock data for orders to deliver
  List<Map<String, dynamic>> orders = [
    {'id': 1, 'item': 'Pizza', 'customer': 'John', 'address': '123 Main St', 'status': 'assigned'},
    {'id': 2, 'item': 'Burger', 'customer': 'Jane', 'address': '456 Elm St', 'status': 'assigned'},
  ];

  void _deliverOrder(int id) {
    setState(() {
      orders.firstWhere((o) => o['id'] == id)['status'] = 'delivered';
    });
  }

  void _deleteOrder(int id) {
    setState(() {
      orders.removeWhere((o) => o['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delivery Dashboard"),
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
            Text("Welcome Delivery Agent: ${widget.agentEmail}", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            const Text("Orders to Deliver:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: orders.where((o) => o['status'] == 'assigned').length,
                itemBuilder: (context, index) {
                  final order = orders.where((o) => o['status'] == 'assigned').toList()[index];
                  return Card(
                    child: ListTile(
                      title: Text("${order['item']} for ${order['customer']}"),
                      subtitle: Text("Address: ${order['address']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            onPressed: () => _deliverOrder(order['id']),
                            child: const Text("Deliver"),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _deleteOrder(order['id']),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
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