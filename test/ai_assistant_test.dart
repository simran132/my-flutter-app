import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/services/ai_assistant.dart';
import 'package:my_first_app/models/food_item.dart';

void main() {
  group('AiAssistant', () {
    test('recommends when asked and cart empty', () {
      final resp = AiAssistant.reply('recommend', []);
      expect(resp.toLowerCase(), contains('cart is empty'));
    });

    test('gives ETA when asked', () {
      final resp = AiAssistant.reply('what is ETA', []);
      expect(resp.toLowerCase(), contains('estimated time'));
    });

    test('suggests combos based on cart contents', () {
      final cart = [
        const FoodItem(
          name: 'Burger',
          image: 'b.png',
          price: 10.0,
          category: 'Snacks', // ✅ added category
        ),
      ];
      final resp = AiAssistant.reply('recommend', cart);
      expect(
        resp.toLowerCase(),
        anyOf(contains('fries'), contains('cappuccino')),
      );
    });
  });
}