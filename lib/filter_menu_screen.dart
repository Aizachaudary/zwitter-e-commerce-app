// lib/screens/filter_menu_screen.dart

import 'package:flutter/material.dart';
import 'catalog_screen.dart';
import '3d_scan_screen.dart'; // Import the 3D Scan screen

class FilterMenuScreen extends StatelessWidget {
  const FilterMenuScreen({super.key});

  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static const Color darkGreenAccent = Color(0xFF83A072);
  static const String customFont = 'CustomHandwrittenFont';

  // Helper to build a clickable menu tile for filtering
  Widget _buildMenuTile(BuildContext context, String title, String? filter) {
    return ListTile(
      title: Text(
        title.toUpperCase(),
        style: const TextStyle(fontFamily: customFont, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 20),
      onTap: () {
        // Navigate back to the Catalog screen, passing the filter value
        // pushAndRemoveUntil ensures the old filtered catalog screens are cleared
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => CatalogScreen(filter: filter)),
              (Route<dynamic> route) => route.isFirst,
        );
      },
    );
  }

  // Helper for the Scanning option
  Widget _buildScanTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.camera_alt, size: 30),
      title: const Text(
        'START 3D SCAN',
        style: TextStyle(fontFamily: customFont, fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey),
      ),
      onTap: () {
        // Navigate directly to the 3D Scan screen
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ThreeDScanScreen()),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        title: const Text('FILTER OPTIONS', style: TextStyle(fontFamily: customFont)),
        backgroundColor: darkGreenAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        children: [
          // 1. Kinetic Zen Filter
          _buildMenuTile(context, 'Kinetic Zen', 'Kinetic Zen'),
          const Divider(),

          // 2. Echoes of the Void Filter
          _buildMenuTile(context, 'Echoes of the Void', 'Echoes of the Void'),
          const Divider(),

          // 3. Separate Scanning Option
          _buildScanTile(context),
          const Divider(),

          // 4. Show All/Reset Filter
          _buildMenuTile(context, 'Show All Designs', null),
          const Divider(),
        ],
      ),
    );
  }
}