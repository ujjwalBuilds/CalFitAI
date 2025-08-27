import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiFoodService {
  static const String _apiKey = 'AIzaSyBxdqBXqOxLYWbDacq3IXjV9cD7hdm80Ek'; // Get from https://makersuite.google.com/app/apikey
  static GenerativeModel? _model;

  static GenerativeModel get model {
    _model ??= GenerativeModel(
      model: 'gemini-2.0-flash-exp', // Latest model with best food recognition
      apiKey: _apiKey,
    );
    return _model!;
  }

  static Future<FoodAnalysisResult> analyzeFood(File imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();

      const prompt = '''
Analyze this food image and provide detailed nutritional information in JSON format.

Please identify:
1. All food items visible in the image
2. Estimated portion sizes for each item
3. Nutritional breakdown (calories, carbs, protein, fat, fiber, sugar, sodium)
4. Individual ingredients if it's a complex dish
5. Health score (1-10 based on nutritional value)

Return the response in this exact JSON format:
{
  "foods": [
    {
      "name": "food item name",
      "portion": "estimated portion size",
      "calories": number,
      "carbs": number,
      "protein": number,
      "fat": number,
      "fiber": number,
      "sugar": number,
      "sodium": number
    }
  ],
  "total_nutrition": {
    "calories": number,
    "carbs": number,
    "protein": number,
    "fat": number,
    "fiber": number,
    "sugar": number,
    "sodium": number
  },
  "health_score": number,
  "analysis": "brief analysis of the meal's nutritional value"
}

Be as accurate as possible with portion sizes and nutritional values.
''';

      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', imageBytes),
        ])
      ];

      final response = await model.generateContent(content);
      final responseText = response.text;

      if (responseText == null) {
        throw Exception('No response from Gemini');
      }

      // Extract JSON from response (Gemini sometimes adds extra text)
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
      if (jsonMatch == null) {
        throw Exception('No valid JSON found in response');
      }

      final jsonString = jsonMatch.group(0)!;
      final jsonData = json.decode(jsonString);

      return FoodAnalysisResult.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to analyze food: $e');
    }
  }
}

// Data models
class FoodAnalysisResult {
  final List<FoodItem> foods;
  final NutritionData totalNutrition;
  final int healthScore;
  final String analysis;

  FoodAnalysisResult({
    required this.foods,
    required this.totalNutrition,
    required this.healthScore,
    required this.analysis,
  });

  factory FoodAnalysisResult.fromJson(Map<String, dynamic> json) {
    return FoodAnalysisResult(
      foods: (json['foods'] as List).map((food) => FoodItem.fromJson(food)).toList(),
      totalNutrition: NutritionData.fromJson(json['total_nutrition']),
      healthScore: json['health_score'],
      analysis: json['analysis'] ?? '',
    );
  }
}

class FoodItem {
  final String name;
  final String portion;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;

  FoodItem({
    required this.name,
    required this.portion,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name'],
      portion: json['portion'],
      calories: (json['calories'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      fiber: json['fiber'] != null ? (json['fiber'] as num).toDouble() : null,
      sugar: json['sugar'] != null ? (json['sugar'] as num).toDouble() : null,
      sodium: json['sodium'] != null ? (json['sodium'] as num).toDouble() : null,
    );
  }
}

class NutritionData {
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;

  NutritionData({
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
  });

  factory NutritionData.fromJson(Map<String, dynamic> json) {
    return NutritionData(
      calories: (json['calories'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      fiber: json['fiber'] != null ? (json['fiber'] as num).toDouble() : null,
      sugar: json['sugar'] != null ? (json['sugar'] as num).toDouble() : null,
      sodium: json['sodium'] != null ? (json['sodium'] as num).toDouble() : null,
    );
  }
}
