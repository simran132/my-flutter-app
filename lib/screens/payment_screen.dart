import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/app_data.dart';
import 'orders_screen.dart';
import 'qr_scanner_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class PaymentScreen extends StatefulWidget {
  final double total;
  const PaymentScreen({super.key, required this.total});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _processing = false;

  Future<void> _completePayment() async {
    if (_processing) return;

    setState(() => _processing = true);

    final user = Supabase.instance.client.auth.currentUser;
    final cart = context.read<CartProvider>();
    final appData = context.read<AppData>();

    if (cart.vendorId == null || cart.vendorName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add items from a vendor first.')),
      );
      setState(() => _processing = false);
      return;
    }

    // ✅ SAVE ORDER TO SUPABASE
    await SupabaseService.saveOrder(
      email: user?.email ?? "guest",
      items: cart.items,
      total: cart.total.toInt(),
    );

    // ✅ SAVE TO VENDOR ORDER SYSTEM
    appData.placeOrder(
      vendorId: cart.vendorId!,
      vendorName: cart.vendorName!,
      customerEmail: user?.email ?? 'guest',
      items: cart.items,
      total: cart.total,
    );

    // ✅ SAVE LOCALLY (existing functionality)
    await cart.placeOrder(
      userId: user?.email ?? 'guest',
      vendorId: cart.vendorId!,
      vendorName: cart.vendorName!,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OrdersScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Total Amount: ₹${widget.total}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // ✅ CASH PAYMENT
            ElevatedButton(
              onPressed: _processing ? null : _completePayment,
              child: const Text('Pay with Cash'),
            ),

            const SizedBox(height: 10),

            // ✅ ONLINE PAYMENT (QR)
            ElevatedButton(
              onPressed: _processing
                  ? null
                  : () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const QRScannerScreen(),
                        ),
                      );

                      if (result != null) {
                        await _completePayment();
                      }
                    },
              child: const Text('Pay Online (Scan QR)'),
            ),
          ],
        ),
      ),
    );
  }
}