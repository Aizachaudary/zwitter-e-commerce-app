// lib/dummy_data.dart

import 'products.dart'; // Assuming this imports the Product class definition

// Define the two product lines (categories)
const String kineticZen = 'Kinetic Zen';
const String echoesOfTheVoid = 'Echoes of the Void';

final List<Product> availableProducts = [
  // --- Kinetic Zen Line ---
  Product(
    id: 'p1',
    name: 'DRIFT',
    price: 2150.00,
    imageUrls: [
      'assets/images/drift_model_1.png',
      'assets/images/drift_model_2.png',
      'assets/images/drift_model_3.png',
      'assets/images/drift_model_4.png',
    ],
    category: kineticZen, // Assigned Category
  ),
  Product(
    id: 'p2',
    name: 'TOKYO',
    price: 2150.00,
    imageUrls: [
      'assets/images/tokyo_model_1.png',
      'assets/images/tokyo_model_2.png',
      'assets/images/tokyo_model_3.png',
      'assets/images/tokyo_model_4.png',
    ],
    category: kineticZen, // Assigned Category
  ),
  Product(
    id: 'p4',
    name: 'SAMURAI',
    price: 2150.00,
    imageUrls: [
      'assets/images/samurai_model_1.png',
      'assets/images/samurai_model_2.png',
      'assets/images/samurai_model_3.png',
      'assets/images/samurai_model_4.png',
      'assets/images/samurai_model_5.png',
    ],
    category: kineticZen, // Assigned Category
  ),
  Product(
    id: 'p6',
    name: 'SKYLINE',
    price: 2150.00,
    imageUrls: [
      'assets/images/skyline_model_1.png',
      'assets/images/skyline_model_3.png',
    ],
    category: kineticZen, // Assigned Category
  ),
  Product(
    id: 'p7',
    name: 'SAKURA',
    price: 2150.00,
    imageUrls: [
      'assets/images/sakura_model_1.png',
      'assets/images/sakura_model_2.png',
      'assets/images/sakura_model_3.png',
      'assets/images/sakura_model_4.png',
    ],
    category: kineticZen, // Assigned Category
  ),
  Product(
    id: 'p11',
    name: 'KOMOREBI',
    price: 2150.00,
    imageUrls: [
      'assets/images/komorebi_model_1.png',
      'assets/images/komorebi_model_2.png',
      'assets/images/komorebi_model_3.png',
      'assets/images/komorebi_model_4.png',
    ],
    category: kineticZen, // Assigned Category
  ),

  // --- Echoes of the Void Line (The Rest) ---
  Product(
    id: 'p3',
    name: 'VOYAGER',
    price: 2150.00,
    imageUrls: [
      'assets/images/voyager_model_1.png',
      'assets/images/voyager_model_2.png',
      'assets/images/voyager_model_3.png',
      'assets/images/voyager_model_4.png',
    ],
    category: echoesOfTheVoid, // Assigned Category
  ),
  Product(
    id: 'p5',
    name: 'WILDFLOWER',
    price: 2150.00,
    imageUrls: [
      'assets/images/wildflower_model_1.png',
      'assets/images/wildflower_model_2.png',
      'assets/images/wildflower_model_3.png',
    ],
    category: echoesOfTheVoid, // Assigned Category
  ),
  Product(
    id: 'p8',
    name: 'PARACHUTES',
    price: 2150.00,
    imageUrls: [
      'assets/images/parachutes_model_1.png',
      'assets/images/parachutes_model_2.png',
      'assets/images/parachutes_model_3.png',
      'assets/images/parachutes_model_4.png',
    ],
    category: echoesOfTheVoid, // Assigned Category
  ),
  Product(
    id: 'p9',
    name: 'MOOD OF THE DAY',
    price: 2150.00,
    imageUrls: [
      'assets/images/moodoftheday_model_1.png',
      'assets/images/moodoftheday_model_2.png',
      'assets/images/moodoftheday_model_3.png',
      'assets/images/moodoftheday_model_4.png',
    ],
    category: echoesOfTheVoid, // Assigned Category
  ),
  Product(
    id: 'p10',
    name: 'PALESTINE',
    price: 2150.00,
    imageUrls: [
      'assets/images/palestine_model_1.png',
      'assets/images/palestine_model_2.png',
      'assets/images/palestine_model_3.png',
      'assets/images/palestine_model_4.png',
    ],
    category: echoesOfTheVoid, // Assigned Category
  ),
];