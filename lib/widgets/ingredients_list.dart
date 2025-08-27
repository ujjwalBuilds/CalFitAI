import 'package:flutter/material.dart';
import '../models/food_response.dart';

class IngredientsList extends StatelessWidget {
  final List<FoodResponse> foodResults;

  const IngredientsList({super.key, required this.foodResults});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Ingredients',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...foodResults.map((food) => _buildIngredientItem(food)),
      ],
    );
  }

  Widget _buildIngredientItem(FoodResponse food) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.restaurant, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.foodEntryName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  '${food.eaten.totalMetricAmount.toInt()}${food.eaten.metricDescription}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
