import 'package:flutter/material.dart';
import '../models/food_response.dart';

class NutritionSummary extends StatelessWidget {
  final List<FoodResponse> foodResults;

  const NutritionSummary({super.key, required this.foodResults});

  @override
  Widget build(BuildContext context) {
    // Calculate total nutrition
    double totalCalories = 0;
    double totalCarbs = 0;
    double totalProtein = 0;
    double totalFat = 0;

    for (var food in foodResults) {
      totalCalories += double.tryParse(food.eaten.totalNutritionalContent.calories) ?? 0;
      totalCarbs += double.tryParse(food.eaten.totalNutritionalContent.carbohydrate) ?? 0;
      totalProtein += double.tryParse(food.eaten.totalNutritionalContent.protein) ?? 0;
      totalFat += double.tryParse(food.eaten.totalNutritionalContent.fat) ?? 0;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNutritionItem('${totalCalories.toInt()}kcal', 'Calories'),
          _buildNutritionItem('${totalCarbs.toInt()}g', 'Carbs'),
          _buildNutritionItem('${totalProtein.toInt()}g', 'Protein'),
          _buildNutritionItem('${totalFat.toInt()}g', 'Fats'),
        ],
      ),
    );
  }

  Widget _buildNutritionItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
