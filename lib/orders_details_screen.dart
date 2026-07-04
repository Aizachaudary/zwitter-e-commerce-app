// lib/screens/order_details_screen.dart

import 'package:flutter/material.dart';
// ⚠️ IMPORTANT: Uncomment the next line and run 'flutter pub get'
// after adding url_launcher to pubspec.yaml
import 'package:url_launcher/url_launcher.dart';

class OrderDetailsScreen extends StatelessWidget {
  // --- REQUIRED DATA FIELDS ---
  final Map<String, String> orderData;
  final double totalAmount;

  const OrderDetailsScreen({
    super.key,
    required this.orderData,
    required this.totalAmount,
  });

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const String customFont = 'CustomHandwrittenFont';
  static const Color darkGreenBand = Color(0xFFA1BC91);

  // --- Mock Data (for demonstration) ---
  final String orderNumber = '#324561435';
  final String estimatedDelivery = '12.09.2025';

  // --- Map Launch Function (Uses received address) ---
  void _launchMapUrl(BuildContext context) async {
    final address = orderData['address'] ?? '';
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery address is missing.')),
      );
      return;
    }

    // Standard Google Maps query link
    // This format works well for both mobile apps (with geo: scheme setup) and web browsers.
    final url = 'http://googleusercontent.com/maps.google.com/search?q=' + Uri.encodeComponent(address);
    final uri = Uri.parse(url);

    // ⚠️ CRITICAL: Uncomment the real API logic for testing on mobile/emulator
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open map for $address. Test on mobile/emulator.')),
      );
      print('Could not launch Google Maps for address: $address');
    }

    // Fallback for Chrome Web testing:
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Simulating map launch for: $address. Check console.')),
    );
    print('✅ Launching Google Maps to: $address');
  }

  @override
  Widget build(BuildContext context) {
    // Extract data from the map
    final String fullName = (orderData['firstName'] ?? '') + ' ' + (orderData['lastName'] ?? '');
    final String deliveryAddress = orderData['address'] ?? 'Address Not Provided';
    final String paymentMethod = orderData['paymentMethod'] ?? 'Unknown';
    final String subtotal = orderData['subtotal'] ?? '0.00';
    final String shippingFee = orderData['shippingFee'] ?? '0.00';


    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        title: const Text('Order Details', style: TextStyle(fontFamily: customFont, color: Colors.black)),
        backgroundColor: darkGreenBand,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Order Header ---
            _buildSectionHeader('ORDER ${orderNumber}', darkGreenBand),
            _buildInfoRow('Customer:', fullName, Colors.black),
            _buildInfoRow('Delivery Date:', estimatedDelivery, Colors.black),

            const SizedBox(height: 20),

            // --- Delivery Address Section ---
            _buildSectionHeader('DELIVERY DETAILS', darkGreenBand),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                deliveryAddress,
                style: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 20),

            // --- Clickable Map Area (API Integration) ---
            _buildSectionHeader('TRACK SHIPMENT (TAP MAP)', darkGreenBand),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _launchMapUrl(context), // Launches map with the actual delivery address
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: darkGreenBand, width: 3),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pin_drop, size: 50, color: darkGreenBand),
                    const Text(
                      'Tap to Open in Google Maps',
                      style: TextStyle(fontFamily: customFont, fontSize: 22, color: darkGreenBand),
                    ),
                    Text(
                      deliveryAddress.split(',').first, // Just show the first line of the address
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Payment & Item Summary (Uses actual calculated totals) ---
            _buildSectionHeader('SUMMARY', darkGreenBand),
            _buildInfoRow('Subtotal:', 'RS $subtotal', Colors.black),
            _buildInfoRow('Shipping Fee:', 'RS $shippingFee', Colors.black),
            _buildInfoRow('Payment Method:', paymentMethod, Colors.black),
            const Divider(color: darkGreenBand, thickness: 2),
            _buildInfoRow('Total:', 'RS ${totalAmount.toStringAsFixed(2)}', darkGreenBand, isBold: true),
          ],
        ),
      ),
    );
  }

  // Helper methods (_buildSectionHeader, _buildInfoRow) remain the same...
  Widget _buildSectionHeader(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      color: color,
      child: Text(
        title,
        style: const TextStyle(fontFamily: customFont, fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 18, fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}