// lib/screens/catalog_screen.dart

import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../products.dart'; // Assumed Product model definition
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'search_screen.dart';
import '3d_scan_screen.dart';
import 'filter_menu_screen.dart'; // <--- FIX: Import the Filter Menu Screen

class CatalogScreen extends StatefulWidget {
  final String? filter; // Parameter for filtering the product grid

  const CatalogScreen({super.key, this.filter});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const String customFont = 'CustomHandwrittenFont';
  static const Color darkGreenBand = Color(0xFFA1BC91);

  // --- Product Data ---
  List<Product> get filteredProducts {
    if (widget.filter == null) {
      return availableProducts; // Show all if no filter is set
    }
    // Filter the products where the category matches the filter string
    return availableProducts.where((p) => p.category == widget.filter).toList();
  }

  int get totalItems => filteredProducts.length;

  // --- UI Build Method ---
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: lightGreenBackground,
      body: Column(
        children: [
          // --- 1. Top Bar (Logo, Search, Filter, Cart) ---
          Padding(
            padding: const EdgeInsets.only(top: 40, bottom: 10),
            child: Column(
              children: [
                // Zwitter Logo (Full Band Style)
                Container(
                  width: screenWidth,
                  height: 60,
                  color: darkGreenBand,
                  child: Image.asset(
                    'assets/images/zwitter_logo_band.png',
                    width: screenWidth,
                    fit: BoxFit.fitWidth,
                  ),
                ),

                const SizedBox(height: 20),

                // Menu, Search, Filter, Cart Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      // Hamburger Menu (FIXED: Navigates to FilterMenuScreen)
                      GestureDetector(
                        onTap: () {
                          // Navigate to the filter menu screen
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FilterMenuScreen()),
                          );
                        },
                        child: const Icon(Icons.menu, size: 28),
                      ),
                      const SizedBox(width: 10),

                      // Search Bar (Tappable to navigate to SearchScreen)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const SearchScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            // Static display for the search bar
                            child: const Row(
                              children: [
                                Icon(Icons.search, size: 20),
                                SizedBox(width: 5),
                                Text('Q', style: TextStyle(fontSize: 18, color: Colors.grey)),
                                Spacer(),
                                Icon(Icons.close, size: 20), // X icon
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Filter Button
                      TextButton(
                        onPressed: () {
                          // Navigate to FilterMenuScreen for filtering
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FilterMenuScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: Text(
                            widget.filter ?? 'FILTER', // Display the active filter or 'FILTER'
                            style: const TextStyle(color: Colors.black, fontSize: 14)
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Cart Icon (Tappable to navigate to CartScreen)
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CartScreen()),
                          );
                        },
                        child: const Icon(Icons.shopping_cart_outlined, size: 28),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- 2. Product Grid (Uses filteredProducts) ---
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 15.0,
                mainAxisSpacing: 15.0,
              ),
              itemCount: totalItems, // Uses the filtered count
              itemBuilder: (context, index) {
                final product = filteredProducts[index]; // Uses the filtered list
                final displayImage = product.imageUrls.first;

                return _buildProductCard(context, product, displayImage);
              },
            ),
          ),

          // --- 3. More About Us ---
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Column(
              children: [
                const Text(
                  'MORE ABOUT US',
                  style: TextStyle(fontFamily: customFont, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                // Social Media Icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/facebook_icon.png', height: 24),
                    const SizedBox(width: 10),
                    const Icon(Icons.email_outlined, size: 24),
                    const SizedBox(width: 10),
                    const Icon(Icons.photo_camera_back, size: 24),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- Product Card Widget (Unchanged) ---
  Widget _buildProductCard(BuildContext context, Product product, String imagePath) {
    return GestureDetector(
      onTap: () {
        // Navigate to the ProductDetailScreen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Container
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(2, 2)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Product Name
          Text(
            product.name,
            style: const TextStyle(fontFamily: customFont, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          // Price
          Text(
            'RS ${product.price.toStringAsFixed(2)}',
            style: const TextStyle(fontFamily: customFont, fontSize: 16),
          ),
        ],
      ),
    );
  }
}