// lib/products.dart

class Product {
  final String id;
  final String name;
  final double price;
  final List<String> imageUrls;
  final String category; // <--- FIX: Added category field

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrls,
    required this.category, // <--- FIX: Added category to the constructor
  });
}