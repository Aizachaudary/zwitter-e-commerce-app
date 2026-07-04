// lib/services/cart_manager.dart

import 'dart:collection';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../cart_items.dart';
import '../products.dart';
import '../dummy_data.dart';

class CartManager {
  // --- Singleton Setup ---
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal();

  final String _cartKey = 'zwitter_cart_items';

  // --- Cart State ---
  final Map<String, CartItem> _items = {};

  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items.values.toList());

  // --- Cart Calculations (Unchanged) ---
  static const double shippingFee = 200.00;

  double get subtotal {
    double total = 0.0;
    for (var item in _items.values) {
      total += item.totalCost;
    }
    return total;
  }
  double get total => subtotal + shippingFee;

  // --- Persistence Methods (Unchanged) ---
  // loadCart and saveCart methods remain the same

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJsonString = prefs.getString(_cartKey);

    if (cartJsonString != null) {
      final List<dynamic> cartList = jsonDecode(cartJsonString);
      _items.clear();
      for (var itemMap in cartList) {
        try {
          final product = availableProducts.firstWhere((p) => p.id == itemMap['productId']);
          final cartItem = CartItem.fromJson(itemMap, product);
          _items[cartItem.id] = cartItem;
        } catch (e) {
          print('Error loading cart item: $e');
        }
      }
    } else {
      // If no saved cart exists, ensure it is empty to allow adding new items
      _items.clear();
      // Optionally re-enable addDummyItems() if you want a default state
      // addDummyItems();
    }
  }

  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartList = _items.values.map((item) => item.toJson()).toList();
    final cartJsonString = jsonEncode(cartList);
    await prefs.setString(_cartKey, cartJsonString);
  }

  // --- NEW: Method for adding items to the cart ---
  void addToCart(Product product, String size, int quantity) {
    final itemId = '${product.id}-$size';

    if (_items.containsKey(itemId)) {
      // If the same item (product + size) exists, increment the quantity
      _items[itemId]!.quantity += quantity;
    } else {
      // If it's a new item, create and add it
      _items[itemId] = CartItem(
        id: itemId,
        product: product,
        size: size,
        quantity: quantity,
      );
    }
    saveCart(); // CRITICAL: Save immediately after adding/updating
  }

  // --- Cart Actions (Updated updateQuantity and clearCart to remove dummy data logic) ---

  void updateQuantity(String itemId, int newQuantity) {
    if (_items.containsKey(itemId)) {
      if (newQuantity > 0) {
        _items[itemId]!.quantity = newQuantity;
      } else {
        _items.remove(itemId);
      }
      saveCart();
    }
  }

  void clearCart() {
    _items.clear();
    saveCart();
  }
// The addDummyItems method has been removed/commented out for production behavior.
}