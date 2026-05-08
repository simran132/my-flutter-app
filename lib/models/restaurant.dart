 import 'food_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String image;
  final double rating;
  final int priceLevel; // 1-3
  final List<FoodItem> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.rating,
    required this.priceLevel,
    required this.menu,
  });
}   