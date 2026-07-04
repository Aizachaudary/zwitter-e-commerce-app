import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class AvatarAPI {
  static const String _baseUrl = "https://zwitter-avatar-api.bsai24011.workers.dev";

  /// Upload photo for avatar generation with body measurements
  ///
  /// IMPORTANT: Your backend API must use these measurements to generate
  /// avatars with different body shapes. The API should:
  /// 1. Calculate BMI from height and weight
  /// 2. Apply body type modifiers (slim, average, toned, muscular, overweight)
  /// 3. Generate 3D model with appropriate proportions
  ///
  /// Example BMI calculations:
  /// - Slim: BMI < 18.5
  /// - Average: BMI 18.5-24.9
  /// - Toned: BMI 20-25 with lower body fat
  /// - Muscular: BMI 25-30 with high muscle mass
  /// - Overweight: BMI > 25
  static Future<String?> uploadPhotoForAvatar({
    required Uint8List imageBytes,
    required String fileName,
    String? height,
    String? weight,
    String? bodyType,
    String? outfitTitle,
  }) async {
    try {
      print("🚀 Starting avatar upload...");
      print("📦 File size: ${(imageBytes.length / 1024 / 1024).toStringAsFixed(2)} MB");

      // Calculate BMI if height and weight provided
      String? bmi;
      if (height != null && weight != null) {
        final h = double.tryParse(height);
        final w = double.tryParse(weight);
        if (h != null && w != null && h > 0) {
          // BMI = weight(kg) / (height(m))^2
          final heightInMeters = h / 100;
          bmi = (w / (heightInMeters * heightInMeters)).toStringAsFixed(2);
          print("📊 Calculated BMI: $bmi");
        }
      }

      // Determine content type from file extension
      String contentTypeStr = 'image/jpeg';
      final extension = fileName.toLowerCase().split('.').last;
      if (extension == 'png') {
        contentTypeStr = 'image/png';
      } else if (extension == 'jpg' || extension == 'jpeg') {
        contentTypeStr = 'image/jpeg';
      }
      print("📄 Content-Type: $contentTypeStr");

      // Create multipart request
      final uri = Uri.parse(_baseUrl);
      final request = http.MultipartRequest('POST', uri);

      // Add file with explicit content type
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: fileName,
          contentType: MediaType.parse(contentTypeStr),
        ),
      );
      print("✅ File attached with content-type: $contentTypeStr");

      // Add form fields with body measurements
      if (height != null && height.isNotEmpty) {
        request.fields['height'] = height;
        print("📏 Height: $height cm");
      }
      if (weight != null && weight.isNotEmpty) {
        request.fields['weight'] = weight;
        print("⚖️ Weight: $weight kg");
      }
      if (bmi != null) {
        request.fields['bmi'] = bmi;
        print("📊 BMI: $bmi");
      }
      if (bodyType != null && bodyType.isNotEmpty) {
        request.fields['body_type'] = bodyType;
        print("🏋️ Body Type: $bodyType");

        // Add body type description for better avatar generation
        String bodyDescription = _getBodyTypeDescription(bodyType, bmi);
        request.fields['body_description'] = bodyDescription;
        print("📝 Body Description: $bodyDescription");
      }
      if (outfitTitle != null && outfitTitle.isNotEmpty) {
        request.fields['outfit_title'] = outfitTitle;
      }

      print("📤 Sending request to: $uri");
      print("Fields: ${request.fields}");

      // Send request with timeout
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      print("📥 Status: ${streamedResponse.statusCode}");

      // Get response body
      final responseBody = await streamedResponse.stream.bytesToString();
      print("📄 Response: $responseBody");

      // Handle successful response
      if (streamedResponse.statusCode == 200 || streamedResponse.statusCode == 201) {
        final data = json.decode(responseBody);

        // Try different possible field names for avatar URL
        String? avatarUrl = data['avatar_url'] as String?;
        avatarUrl ??= data['avatarUrl'] as String?;
        avatarUrl ??= data['model_url'] as String?;
        avatarUrl ??= data['url'] as String?;

        if (avatarUrl != null && avatarUrl.isNotEmpty) {
          print("🎉 Success! Avatar URL: $avatarUrl");
          return avatarUrl;
        } else {
          throw Exception('No avatar URL in response. Response: $responseBody');
        }
      }
      // Handle client errors
      else if (streamedResponse.statusCode == 400) {
        try {
          final errorData = json.decode(responseBody);
          final errorMsg = errorData['message'] ?? errorData['error'] ?? responseBody;
          throw Exception('Bad Request: $errorMsg');
        } catch (e) {
          throw Exception('Bad Request: $responseBody');
        }
      }
      // Handle server errors
      else {
        throw Exception('Server error: ${streamedResponse.statusCode} - $responseBody');
      }
    } on TimeoutException {
      throw Exception('Request timed out');
    } catch (e) {
      print("❌ Error: $e");
      rethrow;
    }
  }

  /// Get body type description based on body type and BMI
  static String _getBodyTypeDescription(String bodyType, String? bmi) {
    final bmiValue = bmi != null ? double.tryParse(bmi) : null;

    switch (bodyType.toLowerCase()) {
      case 'slim':
        return 'Lean body with narrow shoulders and hips, minimal body fat, '
            'height-to-weight ratio indicates slender build${bmiValue != null && bmiValue < 18.5 ? " (BMI: $bmi - underweight range)" : ""}';

      case 'average':
        return 'Balanced proportions with moderate muscle definition, '
            'healthy body fat percentage, standard shoulder-to-hip ratio'
            '${bmiValue != null && bmiValue >= 18.5 && bmiValue < 25 ? " (BMI: $bmi - normal range)" : ""}';

      case 'toned':
        return 'Athletic build with visible muscle definition, low body fat, '
            'defined shoulders and arms, flat abdomen, V-shaped torso'
            '${bmiValue != null ? " (BMI: $bmi with high muscle-to-fat ratio)" : ""}';

      case 'muscular':
        return 'Well-developed musculature, broad shoulders, defined chest, '
            'thick arms and legs, high muscle mass, low-to-moderate body fat'
            '${bmiValue != null && bmiValue >= 25 ? " (BMI: $bmi - higher due to muscle mass)" : ""}';

      case 'overweight':
        return 'Larger body frame with higher body fat percentage, '
            'rounded shoulders, fuller midsection, thicker limbs'
            '${bmiValue != null && bmiValue >= 25 ? " (BMI: $bmi - overweight range)" : ""}';

      default:
        return 'Standard body proportions based on height and weight measurements';
    }
  }

  /// Test connection to the avatar API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl)).timeout(
        const Duration(seconds: 10),
      );
      return response.statusCode == 200 || response.statusCode == 405; // 405 if GET not allowed but server is up
    } catch (e) {
      print("Connection test failed: $e");
      return false;
    }
  }
}