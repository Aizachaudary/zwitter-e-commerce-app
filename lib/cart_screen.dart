// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import '../cart_items.dart';
import '../cart_manager.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartManager _cartManager = CartManager();

  // Tracks if cart data has finished loading from local storage
  late Future<void> _loadCartFuture;

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const Color darkGreenItemContainer = Color(0xFFA1BC91);
  static const Color buttonColor = Colors.black;
  static const String customFont = 'CustomHandwrittenFont';

  @override
  void initState() {
    super.initState();
    // Start loading the cart data when the widget initializes
    _loadCartFuture = _cartManager.loadCart();
  }

  void _updateItemQuantity(String itemId, int delta) {
    setState(() {
      // Find item in the current state
      CartItem? item;
      try {
        item = _cartManager.items.firstWhere((i) => i.id == itemId);
      } catch (e) {
        // If item is not found, do nothing
        return;
      }

      int newQuantity = item.quantity + delta;

      // Update quantity via manager, which handles saving the state
      _cartManager.updateQuantity(itemId, newQuantity);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use FutureBuilder to wait for cart data to load
    return FutureBuilder(
      future: _loadCartFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Display a simple loading indicator
          return const Scaffold(
            backgroundColor: lightGreenBackground,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Once data is loaded, display the cart UI
        return _buildCartUI(context);
      },
    );
  }

  // Method containing the actual UI build logic
  Widget _buildCartUI(BuildContext context) {
    final cartItems = _cartManager.items;

    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'YOUR CART',
          style: TextStyle(fontFamily: customFont, fontSize: 30, color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // --- 1. List of Cart Items ---
                  if (cartItems.isNotEmpty)
                    ...cartItems.map((item) => _buildCartItemCard(item)).toList()
                  else
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50.0),
                        child: Text(
                          'Your cart is empty!',
                          style: TextStyle(fontFamily: customFont, fontSize: 24),
                        ),
                      ),
                    ),

                  const SizedBox(height: 30),

                  // --- 2. Discount Codes Section ---
                  _buildDiscountSection(),

                  const SizedBox(height: 30),

                  // --- 3. Price Summary ---
                  _buildPriceSummary(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // --- 4. Checkout Button ---
          _buildCheckoutButton(context),
        ],
      ),
    );
  }

  // Helper for Cart Item Card (remains the same)
  Widget _buildCartItemCard(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: darkGreenItemContainer,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 80,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.product.imageUrls.first,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.image_not_supported, color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(width: 15),

          // Product Details (Name, Size, Price)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name.toUpperCase(),
                  style: const TextStyle(fontFamily: customFont, fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const Text(
                  'KINETIC ZEN T2025',
                  style: TextStyle(fontFamily: customFont, fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'RS ${item.totalCost.toStringAsFixed(2)}',
                      style: const TextStyle(fontFamily: customFont, fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),

                    // Size Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        item.size.toUpperCase(),
                        style: const TextStyle(fontFamily: customFont, fontSize: 16, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Quantity Selector (Minus and Plus Buttons)
          _buildQuantitySelector(item),
        ],
      ),
    );
  }

  // Helper for Quantity Selector
  Widget _buildQuantitySelector(CartItem item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Minus Button
        _buildQuantityButton(item.id, -1, Icons.remove),

        // Quantity Display
        Container(
          alignment: Alignment.center,
          width: 30,
          child: Text(
            '${item.quantity}',
            style: const TextStyle(fontFamily: customFont, fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),

        // Plus Button
        _buildQuantityButton(item.id, 1, Icons.add),
      ],
    );
  }

  // Helper for Quantity Buttons
  Widget _buildQuantityButton(String itemId, int delta, IconData icon) {
    return InkWell(
      onTap: () => _updateItemQuantity(itemId, delta),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }

  // Helper for Discount Section
  Widget _buildDiscountSection() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Colors.black),
            ),
            child: const Text(
              'DISCOUNT CODES OR VOUCHERS',
              style: TextStyle(fontFamily: customFont, fontSize: 16, color: Colors.black),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          ),
          child: const Text('APPLY', style: TextStyle(fontFamily: customFont, fontSize: 16, color: Colors.white)),
        ),
      ],
    );
  }

  // Helper for Price Summary
  Widget _buildPriceSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummaryRow('SUBTOTAL', _cartManager.subtotal),
        const SizedBox(height: 10),
        _buildSummaryRow('SHIPPING FEE', CartManager.shippingFee),
        const Divider(color: Colors.black, thickness: 1.5, height: 20),
        _buildSummaryRow('TOTAL', _cartManager.total, isTotal: true),
      ],
    );
  }

  // Helper for individual summary rows
  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: customFont,
            fontSize: isTotal ? 24 : 20,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          'RS ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontFamily: customFont,
            fontSize: isTotal ? 24 : 20,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // Helper for Checkout Button
  Widget _buildCheckoutButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: lightGreenBackground,
      ),
      child: ElevatedButton(
        onPressed: _cartManager.items.isNotEmpty
            ? () {
          // Navigate to the Checkout Screen
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
          );
        }
            : null, // Disable button if cart is empty
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text(
          'CHECKOUT',
          style: TextStyle(fontFamily: customFont, fontSize: 24, color: Colors.white),
        ),
      ),
    );
  }
}