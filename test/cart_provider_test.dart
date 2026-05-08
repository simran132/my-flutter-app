import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/providers/cart_provider.dart';
import 'package:my_first_app/models/food_item.dart';

void main() {
  group('CartProvider', () {
    late CartProvider cart;

    setUp(() {
      cart = CartProvider();
    });

    test('starts empty', () {
      expect(cart.count, 0);
      expect(cart.total, 0.0);
      expect(cart.items, isEmpty);
    });

    test('addItem increases count and total', () {
      final item = const FoodItem(
        name: 'Test',
        image: 'img.png',
        price: 10.5,
        category: 'Snacks', // ✅ added category
      );
      cart.addItem(item, vendorId: 'testVendor', vendorName: 'Test Vendor');
      expect(cart.count, 1);
      expect(cart.items, contains(item));
      expect(cart.total, 10.5);
    });

    test('removeAt and removeItem update state', () {
      final a = const FoodItem(
        name: 'A',
        image: 'a.png',
        price: 5.0,
        category: 'Drinks', // ✅ added category
      );
      final b = const FoodItem(
        name: 'B',
        image: 'b.png',
        price: 7.5,
        category: 'Snacks', // ✅ added category
      );
      cart.addItem(a, vendorId: 'testVendor', vendorName: 'Test Vendor');
      cart.addItem(b, vendorId: 'testVendor', vendorName: 'Test Vendor');
      expect(cart.count, 2);
      cart.removeAt(0);
      expect(cart.count, 1);
      expect(cart.items.first.name, 'B');
      cart.removeItem(b);
      expect(cart.count, 0);
    });

    test('clear empties the cart', () {
      cart.addItem(const FoodItem(
        name: 'X',
        image: 'x.png',
        price: 2.0,
        category: 'Snacks', // ✅ added category
      ), vendorId: 'testVendor', vendorName: 'Test Vendor');
      expect(cart.count, 1);
      cart.clear();
      expect(cart.count, 0);
    });
  });
}