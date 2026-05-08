class FoodItem {
  final String name;
  final String image; // can be empty string if no image
  final double price;
  final String category;

  const FoodItem({
    required this.name,
    required this.image,
    required this.price,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'image': image,
        'price': price,
        'category': category,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name'],
      image: json['image'] ?? '',
      price: (json['price'] as num).toDouble(),
      category: json['category'] ?? json['canteen'] ?? '',
    );
  }
}