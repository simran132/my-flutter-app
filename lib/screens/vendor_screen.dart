import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_data.dart';
import '../models/food_item.dart';
import 'profile_screen.dart';

class VendorScreen extends StatefulWidget {
  final String vendorEmail;
  const VendorScreen({super.key, required this.vendorEmail});

  @override
  State<VendorScreen> createState() => _VendorScreenState();
}

class _VendorScreenState extends State<VendorScreen> {
  String selectedVendorId = 'canteen1';
  bool isLoadingMenu = false;

  @override
  void initState() {
    super.initState();
    _loadMenuForVendor(selectedVendorId);
  }

  Future<void> _loadMenuForVendor(String vendorId) async {
    setState(() => isLoadingMenu = true);
    final appData = context.read<AppData>();
    await appData.fetchFoods(vendorId);
    setState(() => isLoadingMenu = false);
  }

  void _selectVendor(String vendorId) {
    setState(() {
      selectedVendorId = vendorId;
    });
    _loadMenuForVendor(vendorId);
  }

  Future<void> _showAddItemDialog(AppData appData) async {
    String newItem = '';
    String priceText = '';
    String imageUrl = '';
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Menu Item"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => newItem = value,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              TextField(
                onChanged: (value) => priceText = value,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price'),
              ),
              TextField(
                onChanged: (value) => imageUrl = value,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (newItem.isNotEmpty && double.tryParse(priceText) != null) {
                  appData.addVendorMenuItem(
                    selectedVendorId,
                    FoodItem(
                      name: newItem,
                      image: imageUrl,
                      price: double.parse(priceText),
                      category: selectedVendorId,
                    ),
                  );
                }
                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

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
            keyboardType: TextInputType.emailAddress,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (agentEmail.trim().isNotEmpty) {
                  appData.assignDeliveryToAgent(orderId, agentEmail.trim());
                }
                Navigator.pop(context);
              },
              child: const Text('Assign'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final vendor = appData.vendorById(selectedVendorId)!;
    final orders = appData.ordersForVendor(selectedVendorId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vendor Dashboard"),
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
            Text(
              "Welcome Vendor: ${widget.vendorEmail}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: appData.vendors.length,
                itemBuilder: (context, index) {
                  final vendorItem = appData.vendors[index];
                  final selected = vendorItem.id == selectedVendorId;
                  return GestureDetector(
                    onTap: () => _selectVendor(vendorItem.id),
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected ? Colors.blue.shade100 : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? Colors.blue : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(vendorItem.canteen,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('${vendorItem.menu.length} items'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text("${vendor.canteen} Menu",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: isLoadingMenu
                  ? const Center(child: CircularProgressIndicator())
                  : vendor.menu.isEmpty
                      ? const Center(child: Text('No items in menu'))
                      : ListView.builder(
                          itemCount: vendor.menu.length,
                          itemBuilder: (context, index) {
                            final item = vendor.menu[index];
                            return ListTile(
                              leading: item.image.isEmpty
                                  ? const Icon(Icons.fastfood, size: 40)
                                  : Image.network(
                                      item.image,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 40),
                                    ),
                              title: Text(item.name),
                              subtitle: Text('₹${item.price.toStringAsFixed(0)}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  appData.removeVendorMenuItem(selectedVendorId, item.name);
                                },
                              ),
                            );
                          },
                        ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showAddItemDialog(appData),
                child: const Text('Add Menu Item'),
              ),
            ),
            const SizedBox(height: 16),
            Text("Orders for ${vendor.canteen}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: orders.isEmpty
                  ? const Center(child: Text('No orders yet'))
                  : ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final orderItems = order.items.map((item) => item.name).join(', ');
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(
                                '${order.items.length} items • ₹${order.total.toStringAsFixed(0)}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Customer: ${order.customerEmail}'),
                                Text('Items: $orderItems'),
                                Text('Status: ${order.status}'),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: order.status == 'pending_vendor'
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextButton(
                                        onPressed: () =>
                                            appData.vendorAcceptOrder(order.id),
                                        child: const Text('Accept'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            appData.vendorRejectOrder(order.id),
                                        child: const Text('Reject'),
                                      ),
                                    ],
                                  )
                                : order.status == 'accepted_by_vendor'
                                    ? TextButton(
                                        onPressed: () =>
                                            _showAssignAgentDialog(appData, order.id),
                                        child: const Text('Assign Delivery'),
                                      )
                                    : Text(order.status),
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