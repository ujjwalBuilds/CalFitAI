import 'eaten.dart';
import 'suggested_serving.dart';
import 'food.dart';

class FoodResponse {
  final int foodId;
  final String foodEntryName;
  final Eaten eaten;
  final SuggestedServing suggestedServing;
  final Food? food;

  FoodResponse({
    required this.foodId,
    required this.foodEntryName,
    required this.eaten,
    required this.suggestedServing,
    this.food,
  });

  factory FoodResponse.fromJson(Map<String, dynamic> json) {
    return FoodResponse(
      foodId: json['food_id'],
      foodEntryName: json['food_entry_name'],
      eaten: Eaten.fromJson(json['eaten']),
      suggestedServing: SuggestedServing.fromJson(json['suggested_serving']),
      food: json['food'] != null ? Food.fromJson(json['food']) : null,
    );
  }
}
