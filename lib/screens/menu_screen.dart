import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/app_data.dart';
import '../models/food_item.dart';

class MenuScreen extends StatefulWidget {
  final String vendorId;
  final String vendorName;

  const MenuScreen({super.key, required this.vendorId, required this.vendorName});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    final appData = context.read<AppData>();
    await appData.fetchFoods(widget.vendorId);
    if (!mounted) return;
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final menu = appData.menuForVendor(widget.vendorId);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vendorName),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : menu.isEmpty
              ? const Center(child: Text("No items available"))
              : ListView.builder(
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final item = menu[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  elevation: 4,
                  child: ListTile(
                    leading: item.image.isEmpty
                        ? const Icon(Icons.fastfood, size: 50)
                        : Image.network(
                            item.image,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                    title: Text(item.name),
                    subtitle: Text("₹${item.price.toStringAsFixed(0)}"),
                    trailing: ElevatedButton(
                      onPressed: () {
                        final added = context.read<CartProvider>().addItem(
                              FoodItem(
                                name: item.name,
                                image: item.image,
                                price: item.price,
                                category: widget.vendorId,
                              ),
                              vendorId: widget.vendorId,
                              vendorName: widget.vendorName,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? '${item.name} added to cart'
                                  : 'Cart already contains items from another vendor',
                            ),
                          ),
                        );
                      },
                      child: const Text('Add'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}