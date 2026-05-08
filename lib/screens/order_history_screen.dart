import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/app_data.dart';
import 'track_order_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? '';
    final orders = appData.orders.where((order) => order.customerEmail == userEmail).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: orders.isEmpty
          ? const Center(child: Text('No past orders'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  child: ListTile(
                    title: Text('Order ${order.id.substring(0, 8)}'),
                    subtitle: Text(
                      '${order.items.length} items • ₹${order.total.toStringAsFixed(2)}',
                    ),
                    trailing: Text('${order.createdAt.toLocal()}'.split('.').first),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order ${order.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...order.items.map(
                                (it) => Text('${it.name} — ₹${it.price.toStringAsFixed(0)}'),
                              ),
                              const SizedBox(height: 8),
                              Text('Total: ₹${order.total.toStringAsFixed(2)}'),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => TrackOrderScreen(order: order),
                                        ),
                                      );
                                    },
                                    child: const Text('Track Order'),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(order.status),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}   