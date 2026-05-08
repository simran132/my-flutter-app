import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'menu_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'ai_assistant_screen.dart';
import 'payment_screen.dart';
import 'canteen_list_screen.dart';
import '../models/restaurant.dart';
import 'restaurant_detail_screen.dart';
import '../providers/cart_provider.dart';
import '../services/app_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Widget _buildCanteens() {
    final appData = context.watch<AppData>();
    final vendors = appData.vendors;
    final sortedVendors = List.from(vendors)..sort((a, b) {
      final distA = appData.calculateDistance(appData.userLocation.latitude, appData.userLocation.longitude, a.lat, a.lon);
      final distB = appData.calculateDistance(appData.userLocation.latitude, appData.userLocation.longitude, b.lat, b.lon);
      return distA.compareTo(distB);
    });

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedVendors.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final vendor = sortedVendors[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MenuScreen(
                  vendorId: vendor.id,
                  vendorName: vendor.canteen,
                ),
              ),
            );
          },
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(vendor.id == 'canteen1'
                      ? Icons.restaurant_menu
                      : vendor.id == 'canteen2'
                          ? Icons.fastfood
                          : vendor.id == 'canteen3'
                              ? Icons.local_cafe
                              : Icons.local_dining,
                      size: 50,
                      color: Colors.blue),
                  const SizedBox(height: 10),
                  Text(
                    vendor.canteen,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CanteenListScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.location_on, color: Colors.blue),
                        tooltip: 'Locate',
                      ),
                      IconButton(
                        onPressed: () {
                          final restaurant = Restaurant(
                            id: vendor.id,
                            name: vendor.canteen,
                            description: vendor.name,
                            image: 'assets/images/burger.png',
                            rating: 4.4,
                            priceLevel: 2,
                            menu: vendor.menu,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RestaurantDetailScreen(
                                restaurant: restaurant,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.restaurant, color: Colors.green),
                        tooltip: 'View',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final userEmail = user?.email ?? "Guest";

    final tabs = <Widget>[
      Scaffold(
        appBar: AppBar(
          title: const Text('Canteens'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Center(
                child: Text(
                  userEmail,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await Supabase.instance.client.auth.signOut();
                navigator.pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              },
            ),
          ],
        ),
        body: _buildCanteens(),
      ),
      const CartScreen(),
      Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(title: const Text('Payment')),
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  final total =
                      context.read<CartProvider>().total;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PaymentScreen(total: total),
                    ),
                  );
                },
                child: const Text('Proceed to Payment'),
              ),
            ),
          );
        },
      ),
      const OrderHistoryScreen(),
      const AiAssistantScreen(),

      // ✅ PROFILE TAB ADDED
      const ProfileScreen(),
    ];

    final appData = context.watch<AppData>();
    final cart = context.watch<CartProvider>();
    final currentUserEmail = Supabase.instance.client.auth.currentUser?.email ?? '';
    final cartCount = cart.count;
    final historyCount = appData.customerNotificationCount(currentUserEmail);

    Widget iconWithBadge(IconData icon, int count) {
      if (count <= 0) return Icon(icon);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints:
                  const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$count',
                style: const TextStyle(
                    color: Colors.white, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.black54,
        onTap: (i) {
          if (i == 3 && currentUserEmail.isNotEmpty) {
            appData.clearCustomerNotifications(currentUserEmail);
          }
          setState(() => _selectedIndex = i);
        },
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: iconWithBadge(Icons.shopping_cart, cartCount),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.payment), label: 'Payment'),
          BottomNavigationBarItem(
            icon: iconWithBadge(Icons.history, historyCount),
            label: 'History'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.smart_toy), label: 'AI'),

          // ✅ NEW PROFILE BUTTON
          const BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}