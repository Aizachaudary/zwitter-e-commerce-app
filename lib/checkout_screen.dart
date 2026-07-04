// lib/screens/checkout_screen.dart

import 'package:flutter/material.dart';
// Note: Assuming CartManager is at the correct relative path:
import '../cart_manager.dart';
import 'orders_details_screen.dart'; // <--- NEW: Import the Order Details screen

// Enum for Payment Options
enum PaymentMethod { cardOnDelivery, cashOnDelivery, walletBank }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // State variables for form management
  PaymentMethod _selectedPayment = PaymentMethod.cardOnDelivery;
  bool _emailOffers = false;
  bool _saveInfo = false;

  // Controllers for form fields
  final _emailController = TextEditingController(text: 'user@example.com');
  final _countryController = TextEditingController(text: 'Pakistan');
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const Color inputFieldBackground = Colors.white;
  static const Color darkGreenInputBar = Color(0xFF83A072);
  static const Color buttonColor = Colors.black;
  static const String customFont = 'CustomHandwrittenFont';

  // Helper for Section Titles
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontFamily: customFont, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Helper for Input Fields with the Dark Green Bar Style
  Widget _buildDarkGreenInputField({
    required TextEditingController controller,
    required String hintText,
    bool isShort = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 40,
      width: isShort ? (MediaQuery.of(context).size.width / 2) - 30 : double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: isShort ? EdgeInsets.zero : const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: darkGreenInputBar,
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: inputFieldBackground, fontSize: 16),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: inputFieldBackground.withOpacity(0.7)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(bottom: 10),
        ),
      ),
    );
  }

  // Helper for Payment Checkboxes
  Widget _buildPaymentOption(String label, PaymentMethod method) {
    bool isSelected = _selectedPayment == method;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = method;
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 15.0),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: isSelected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            Text(
              label.toUpperCase(),
              style: const TextStyle(fontFamily: customFont, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double totalAmount = CartManager().total;

    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'CHECKOUT',
          style: TextStyle(fontFamily: customFont, fontSize: 30, color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- CONTACT SECTION ---
                  _buildSectionTitle('CONTACT'),
                  _buildDarkGreenInputField(controller: _emailController, hintText: 'EMAIL'),

                  // Email Offers Checkbox
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _emailOffers,
                          onChanged: (val) => setState(() => _emailOffers = val ?? false),
                          activeColor: darkGreenInputBar,
                          checkColor: Colors.white,
                        ),
                        const Text(
                          'EMAIL ME WITH NEWS AND OFFERS',
                          style: TextStyle(fontFamily: customFont, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  // --- DELIVERY SECTION ---
                  _buildSectionTitle('DELIVERY'),
                  _buildDarkGreenInputField(controller: _countryController, hintText: 'COUNTRY/REGION'),

                  // First Name / Last Name Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDarkGreenInputField(controller: _firstNameController, hintText: 'FIRST NAME', isShort: true),
                      _buildDarkGreenInputField(controller: _lastNameController, hintText: 'LAST NAME', isShort: true),
                    ],
                  ),
                  // FIX: Add SizedBox here to match spacing of other fields
                  const SizedBox(height: 15),

                  _buildDarkGreenInputField(controller: _addressController, hintText: 'ADDRESS'),
                  _buildDarkGreenInputField(controller: _phoneController, hintText: 'PHONE', keyboardType: TextInputType.phone),

                  // Save Info Checkbox
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _saveInfo,
                          onChanged: (val) => setState(() => _saveInfo = val ?? false),
                          activeColor: darkGreenInputBar,
                          checkColor: Colors.white,
                        ),
                        const Text(
                          'SAVE THIS INFORMATION FOR THE NEXT TIME',
                          style: TextStyle(fontFamily: customFont, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  // --- PAYMENT SECTION ---
                  _buildSectionTitle('PAYMENT'),
                  _buildPaymentOption('CARD ON DELIVERY', PaymentMethod.cardOnDelivery),
                  _buildPaymentOption('CASH ON DELIVERY', PaymentMethod.cashOnDelivery),
                  _buildPaymentOption('WALLET/BANK/ACCOUNT', PaymentMethod.walletBank),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // --- COMPLETE ORDER Button ---
          _buildCompleteOrderButton(totalAmount),
        ],
      ),
    );
  }

  // Helper for Complete Order Button (UPDATED to navigate to OrderDetailsScreen)
  Widget _buildCompleteOrderButton(double totalAmount) {
    void placeOrder() {
      // 1. Compile User Data from controllers and state
      final Map<String, String> orderData = {
        'email': _emailController.text,
        'country': _countryController.text,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'address': _addressController.text,
        'phone': _phoneController.text,
        'paymentMethod': _selectedPayment.toString().split('.').last, // e.g., 'cardOnDelivery'
        'subtotal': CartManager().subtotal.toStringAsFixed(2),
        'shippingFee': CartManager.shippingFee.toStringAsFixed(2),
      };

      // 2. Clear Cart and Navigate to OrderDetailsScreen
      CartManager().clearCart();

      // Navigate to the OrderDetailsScreen, passing the actual data
      // pushAndRemoveUntil navigates to the new screen and removes all previous routes
      // until it hits the home route (route.isFirst), ensuring the user can't press back to the cart/checkout flow
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OrderDetailsScreen(
            orderData: orderData,
            totalAmount: totalAmount,
          ),
        ),
            (Route<dynamic> route) => route.isFirst,
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: lightGreenBackground,
      ),
      child: ElevatedButton(
        onPressed: placeOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text(
          'COMPLETE ORDER',
          style: TextStyle(fontFamily: customFont, fontSize: 24, color: Colors.white),
        ),
      ),
    );
  }
}