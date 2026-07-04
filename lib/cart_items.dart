// lib/models/cart_item.dart

import 'products.dart';

class CartItem {
  final String id;
  final Product product;
  final String size;
  int quantity;

  CartItem({
    required this.id,
    required this.product,
    required this.size,
    required this.quantity,
  });

  // Getter for the total cost of this line item
  double get totalCost => product.price * quantity;

  // --- NEW: Convert CartItem to a Map for saving ---
  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': product.id, // Save only the product ID
    'size': size,
    'quantity': quantity,
  };

  // --- NEW: Create CartItem from a Map (requires the product data) ---
  factory CartItem.fromJson(Map<String, dynamic> json, Product product)
  {
    return CartItem(
      id: json['id'] as String,
      product: product,
      size: json['size'] as String,
      quantity: json['quantity'] as int,
    );
  }
}