import 'package:flutter/material.dart';
// Import the SplashScreen file so the app knows where to start
import 'splash_screen.dart';

void main() {
  // The main function is the entry point for all Flutter apps.
  runApp(const ZwitterApp());
}

class ZwitterApp extends StatelessWidget {
  const ZwitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // The app title, used by the operating system
      title: 'Zwitter - Next-Gen Fashion',
      // Good practice to set this to false for final apps
      debugShowCheckedModeBanner: false,

      // Define the primary look and feel (Theming is important for UI Design)
      theme: ThemeData(
        // You can define primary colors here based on your mockup
        primarySwatch: Colors.green, // Placeholder

        // Define the custom font family for the entire app if you have one
        // fontFamily: 'CustomHandwrittenFont',

        // Set the default visual density
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      // Set the initial screen to the SplashScreen
      // The SplashScreen will handle the 3-second delay and then navigate to LoginScreen
      home: const SplashScreen(),
    );
  }
}