// lib/screens/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'products.dart'; // Assumed Product model definition
import 'cart_screen.dart';
import 'cart_manager.dart'; // Import CartManager for persistence
import 'filter_menu_screen.dart'; // <--- NEW: Import FilterMenuScreen

// Enum for Size Options
enum AvailableSize { XS, S, M, L, XL }

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // State management variables
  AvailableSize _selectedSize = AvailableSize.XS; // Default to XS
  int _quantity = 1;
  String _currentImageUrl = ''; // Tracks the main image being viewed

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const Color buttonColor = Colors.black;
  static const String customFont = 'CustomHandwrittenFont';

  @override
  void initState() {
    super.initState();
    // Initialize the main image URL to the first image in the list
    _currentImageUrl = widget.product.imageUrls.first;
  }

  void _updateQuantity(int delta) {
    setState(() {
      _quantity = (_quantity + delta).clamp(1, 10); // Clamp quantity between 1 and 10
    });
  }

  // Function to show the Size Chart Pop-up (Unchanged)
  void _showSizeChart(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent, // Make dialog background transparent
          insetPadding: const EdgeInsets.all(10),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              // Size Chart Image
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  'assets/images/size_chart.png', // Your size chart image asset
                  fit: BoxFit.contain,
                ),
              ),
              // Close Button
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(); // Dismiss the dialog
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: const Icon(Icons.close, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine the product title based on the mockup
    String productTitle = widget.product.name.toUpperCase();
    String productSubTitle = widget.product.name == 'VOYAGER' ?
    'ECHOES OF THE VOID - F2025' :
    'OVERSIZED TSHIRT';

    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. Main Product Image Display ---
            _buildMainImageViewer(),

            const SizedBox(height: 20),

            // --- 2. Product Name and Details ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$productTitle -',
                      style: const TextStyle(fontFamily: customFont, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      productSubTitle,
                      style: const TextStyle(fontFamily: customFont, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  'RS ${widget.product.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontFamily: customFont, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // --- 3. Size Selection AND Size Chart Icon ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSizeSelector(),
                // Size Chart Icon
                GestureDetector(
                  onTap: () => _showSizeChart(context),
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.black),
                    ),
                    child: const Icon(Icons.straighten, size: 24, color: Colors.black), // Ruler icon
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- 4. Quantity Selector ---
            _buildQuantitySelector(),

            const SizedBox(height: 40),

            // --- 5. Action Buttons (ADD TO CART & BUY IT NOW) ---
            _buildActionButtons(context),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Helper for the Main Image and Thumbnail Scroller (Unchanged)
  Widget _buildMainImageViewer() {
    return Column(
      children: [
        // Main Image (Current View)
        Container(
          height: MediaQuery.of(context).size.width * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              _currentImageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.image_not_supported, size: 50)),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Thumbnail Scroller (Image Carousel)
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.product.imageUrls.length,
            itemBuilder: (context, index) {
              final imageUrl = widget.product.imageUrls[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () {
                    // Update the main displayed image
                    setState(() {
                      _currentImageUrl = imageUrl;
                    });
                  },
                  child: Container(
                    width: 70,
                    decoration: BoxDecoration(
                      border: _currentImageUrl == imageUrl
                          ? Border.all(color: Colors.black, width: 3)
                          : null,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.asset(imageUrl, fit: BoxFit.cover),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Helper for Size Selection (Unchanged)
  Widget _buildSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SIZE',
          style: TextStyle(fontFamily: customFont, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Row(
          children: AvailableSize.values.map((size) {
            String sizeString = size.toString().split('.').last;
            // Only show sizes XS, S, M, L as per mockup style
            if (sizeString == 'XS' || sizeString == 'S' || sizeString == 'M' || sizeString == 'L') {
              return Padding(
                padding: const EdgeInsets.only(right: 15.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedSize = size;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: _selectedSize == size ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.black),
                    ),
                    child: Text(
                      sizeString,
                      style: TextStyle(
                        fontFamily: customFont,
                        color: _selectedSize == size ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink(); // Hide other sizes
          }).toList(),
        ),
      ],
    );
  }

  // Helper for Quantity Selection (Unchanged)
  Widget _buildQuantitySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('QUANTITY', style: TextStyle(fontFamily: customFont, fontSize: 18)),
        Row(
          children: [
            // Decrease Button
            _buildQuantityButton(Icons.remove, -1),
            // Quantity Display
            Container(
              alignment: Alignment.center,
              width: 30,
              child: Text(
                '$_quantity',
                style: const TextStyle(fontFamily: customFont, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            // Increase Button
            _buildQuantityButton(Icons.add, 1),
          ],
        ),
      ],
    );
  }

  // Helper for Quantity Buttons (Unchanged)
  Widget _buildQuantityButton(IconData icon, int delta) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
      ),
      child: InkWell(
        onTap: () => _updateQuantity(delta),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }

  // Helper for Action Buttons (UPDATED SnackBar Logic)
  Widget _buildActionButtons(BuildContext context) {
    final CartManager cartManager = CartManager(); // Access manager
    final String selectedSize = _selectedSize.toString().split('.').last;

    void addToCart() {
      // 1. Add item to the persistent cart
      cartManager.addToCart(
          widget.product,
          selectedSize,
          _quantity
      );

      // 2. Show SnackBar with ACTION button to navigate to filter menu
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $_quantity of ${widget.product.name} (Size: $selectedSize) to cart!'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'BROWSE', // Action label
            textColor: Colors.red,
            onPressed: () {
              // Navigate to the filter menu screen
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FilterMenuScreen()),
              );
            },
          ),
        ),
      );

      // 3. Optional: Reset quantity to 1 after adding
      setState(() {
        _quantity = 1;
      });
    }

    // Navigates to CartScreen and adds item
    void buyItNow() {
      // 1. Add item to the persistent cart
      cartManager.addToCart(
          widget.product,
          selectedSize,
          _quantity
      );

      // 2. Navigate to the Cart Screen
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
    }

    return Column(
      children: [
        // ADD TO CART Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: addToCart, // Calls the updated function
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('ADD TO CART', style: TextStyle(fontFamily: customFont, fontSize: 20, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 15),
        // BUY IT NOW Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: buyItNow, // Calls the updated function
            style: ElevatedButton.styleFrom(
              backgroundColor: lightGreenBackground,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Colors.black),
              ),
            ),
            child: const Text('BUY IT NOW', style: TextStyle(fontFamily: customFont, fontSize: 20, color: Colors.black)),
          ),
        ),
      ],
    );
  }
}