import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_response.dart';
import '../utils/constants.dart';

class FatSecretApiService {
  static String? _accessToken;
  static DateTime? _tokenExpiry;

  static Future<String> _getAccessToken() async {
    // Check if token is still valid
    if (_accessToken != null && _tokenExpiry != null && DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    try {
      final url = Uri.parse(ApiConstants.tokenUrl);

      // Create Basic Auth header
      final credentials = base64Encode(utf8.encode('${ApiConstants.clientId}:${ApiConstants.clientSecret}'));

      // Make the token request
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'grant_type=client_credentials&scope=premier',
      );

      print('Token request status: ${response.statusCode}');
      print('Token response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];

        // Token typically expires in 1 hour
        final expiresIn = data['expires_in'] ?? 3600;
        _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));

        print('Access token obtained successfully');
        return _accessToken!;
      } else {
        // Handle different error cases
        String errorMessage = 'HTTP ${response.statusCode}';

        try {
          final errorData = json.decode(response.body);
          errorMessage = errorData['error_description'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
          errorMessage = response.body;
        }

        throw Exception('Token request failed: $errorMessage');
      }
    } catch (e) {
      print('Token request error: $e');
      throw Exception('Failed to get access token: $e');
    }
  }

  static Future<List<FoodResponse>> analyzeImage(File imageFile) async {
    try {
      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Check image size (FatSecret has limits)
      if (base64Image.length > 1148549) {
        throw Exception('Image too large. Please use a smaller image.');
      }

      // Get access token
      final accessToken = await _getAccessToken();

      // Prepare request body
      final requestBody = {
        'image_b64': base64Image,
        'region': ApiConstants.region,
        'language': ApiConstants.language,
        'include_food_data': true,
      };

      print('Making image recognition request...');

      // Make API call
      final url = Uri.parse(ApiConstants.imageRecognitionUrl);
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      print('Image recognition status: ${response.statusCode}');
      print('Image recognition response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> foodResponses = data['food_response'] ?? [];

        if (foodResponses.isEmpty) {
          throw Exception('No food items detected in the image. Please try with a clearer image of food.');
        }

        return foodResponses.map((food) => FoodResponse.fromJson(food)).toList();
      } else {
        String errorMessage = 'HTTP ${response.statusCode}';

        try {
          final errorData = json.decode(response.body);

          // Handle specific FatSecret error codes
          if (errorData['error'] != null) {
            final errorCode = errorData['error']['code'];
            final errorMsg = errorData['error']['message'];

            switch (errorCode) {
              case 211:
                errorMessage = 'No food item detected in the image';
                break;
              case 5:
                errorMessage = 'Invalid API credentials';
                break;
              case 9:
                errorMessage = 'Invalid or expired access token';
                break;
              case 13:
                errorMessage = 'Invalid access token';
                break;
              case 14:
                errorMessage = 'Missing required scope';
                break;
              default:
                errorMessage = errorMsg ?? 'API Error $errorCode';
            }
          }
        } catch (e) {
          errorMessage = response.body;
        }

        throw Exception('Image analysis failed: $errorMessage');
      }
    } catch (e) {
      print('Image analysis error: $e');
      throw Exception('Failed to analyze image: $e');
    }
  }

  // Test method to verify API credentials
  static Future<bool> testCredentials() async {
    try {
      await _getAccessToken();
      return true;
    } catch (e) {
      print('Credential test failed: $e');
      return false;
    }
  }
}
