import '../models/restaurant.dart';
import '../models/food_item.dart';

final sampleRestaurants = <Restaurant>[
  Restaurant(
    id: 'r1',
    name: 'Distance Canteen',
    description: 'Popular spot for quick bites and hot meals.',
    image: 'assets/images/burger.png',
    rating: 4.3,
    priceLevel: 1,
    menu: const [
      FoodItem(name: 'Burger', image: 'assets/images/burger.png', price: 99.0, category: 'Snacks'),
      FoodItem(name: 'Coffee', image: 'assets/images/coffee.png', price: 29.0, category: 'Beverage'),
      FoodItem(name: 'Dosa', image: 'assets/images/dosa.png', price: 79.0, category: 'Breakfast'),
    ],
  ),
  Restaurant(
    id: 'r2',
    name: 'Main Gate Canteen',
    description: 'Popular spot for quick bites and hot meals.',
    image: 'assets/images/burger.png',
    rating: 4.3,
    priceLevel: 1,
    menu: const [
      FoodItem(name: 'Burger', image: 'assets/images/burger.png', price: 99.0, category: 'Snacks'),
      FoodItem(name: 'Coffee', image: 'assets/images/coffee.png', price: 29.0, category: 'Beverage'),
      FoodItem(name: 'Dosa', image: 'assets/images/dosa.png', price: 79.0, category: 'Breakfast'),
    ],
  ),
  Restaurant(
    id: 'r3',
    name: 'Gossip Corner',
    description: 'Popular spot for quick bites and hot meals.',
    image: 'assets/images/burger.png',
    rating: 4.3,
    priceLevel: 1,
    menu: const [
      FoodItem(name: 'Burger', image: 'assets/images/burger.png', price: 99.0, category: 'Snacks'),
      FoodItem(name: 'Coffee', image: 'assets/images/coffee.png', price: 29.0, category: 'Beverage'),
      FoodItem(name: 'Dosa', image: 'assets/images/dosa.png', price: 79.0, category: 'Breakfast'),
    ],
  ),
  Restaurant(
    id: 'r4',
    name: 'Nescafe',
    description: 'Great coffee and light meals.',
    image: 'assets/images/coffee.png',
    rating: 4.0,
    priceLevel: 2,
    menu: const [
      FoodItem(name: 'Burger', image: 'assets/images/burger.png', price: 99.0, category: 'Snacks'),
      FoodItem(name: 'Coffee', image: 'assets/images/coffee.png', price: 29.0, category: 'Beverage'),
      FoodItem(name: 'Dosa', image: 'assets/images/dosa.png', price: 79.0, category: 'Breakfast'),
    ],
  ),
];