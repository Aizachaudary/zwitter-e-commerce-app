import 'package:flutter/material.dart';
import 'dart:async';
// We are currently bypassing the LoginScreen for testing
// import 'login_screen.dart';
import 'catalog_screen.dart'; // Navigate directly to Catalog for testing

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Constants
  static const Color lightGreen = Color(0xFFF0F5E6);
  static const Color darkGreenBand = Color(0xFFA1BC91);

  @override
  void initState() {
    super.initState();
    // Set a timer for 3 seconds (3000 milliseconds)
    Timer(const Duration(milliseconds: 3000), () {
      // Navigate DIRECTLY to CatalogScreen for testing
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const CatalogScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: lightGreen,
      // Wrapping the body in SafeArea helps prevent overflow issues from status bars/notches
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Top Leaf Branch
              // Using Align.centerLeft pulls the stem to the left edge.
              Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/images/top_leaf_branch.png',
                  // Using 110% of screen width to ensure the stem goes slightly off-screen
                  width: screenWidth * 1.1,
                  fit: BoxFit.fitWidth,
                ),
              ),

              const SizedBox(height: 10),

              // 2. The 'Zwitter' Logo Band
              Container(
                color: darkGreenBand,
                child: Image.asset(
                  'assets/images/zwitter_logo_band.png',
                  width: screenWidth,
                  height: screenWidth * 0.4,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 10),

              // 3. Bottom Leaf Branch
              // Using Align.centerRight pulls the stem to the right edge.
              Align(
                alignment: Alignment.centerRight,
                child: Image.asset(
                  'assets/images/bottom_leaf_branch.png',
                  width: screenWidth * 1.1,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}