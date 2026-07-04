// lib/screens/search_screen.dart (Final Search Overlay/List View)

import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../products.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _filteredProducts = [];
  String _currentQuery = '';

  // Constants
  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const String customFont = 'CustomHandwrittenFont';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String query = _searchController.text.trim();
    if (query == _currentQuery) return;

    setState(() {
      _currentQuery = query;
      if (query.isEmpty) {
        _filteredProducts = [];
      } else {
        // Filter products whose name starts with the query (case-insensitive)
        _filteredProducts = availableProducts
            .where((product) => product.name.toLowerCase().startsWith(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine the list of results or placeholders to display
    List<Widget> resultsContent;

    if (_filteredProducts.isNotEmpty) {
      // If products found, map them to result cards
      resultsContent = _filteredProducts.map((product) => _buildProductResultCard(context, product)).toList();
    } else if (_currentQuery.isNotEmpty) {
      // If query is present but no products found
      resultsContent = [
        const Center(
          child: Text('No matching products found.', style: TextStyle(fontSize: 18)),
        ),
      ];
    } else {
      // If search bar is empty
      resultsContent = [
        const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 50.0),
            child: Text('Start typing to see product results.', style: TextStyle(fontSize: 18)),
          ),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(), // Navigate back to Catalog
        ),
        title: _buildSearchBar(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display "Search for 'query'" header only if typing
            if (_currentQuery.isNotEmpty)
              Text(
                'Search for "$_currentQuery"',
                style: const TextStyle(fontFamily: customFont, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 10),

            // --- Search Results List (Vertical) ---
            ...resultsContent, // CRITICAL FIX: Use spread operator on the calculated list

            // Padding at the bottom for scroll
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // Helper to build the search input field within the AppBar
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.only(right: 20.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search Zwitter...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (_currentQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  // Re-triggers _onSearchChanged to clear results
                },
                child: const Icon(Icons.close, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  // Helper to build a single product result card (List view style)
  Widget _buildProductResultCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        // Navigate to the Product Detail Screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image Thumbnail
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                image: DecorationImage(
                  image: AssetImage(product.imageUrls.first),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 15),
            // Product Name and Price
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.toUpperCase(),
                    style: const TextStyle(fontFamily: customFont, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'RS ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontFamily: customFont, fontSize: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}