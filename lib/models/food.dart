class Food {
  final String foodId;
  final String foodName;
  final String foodType;
  final String? foodUrl;

  Food({
    required this.foodId,
    required this.foodName,
    required this.foodType,
    this.foodUrl,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      foodId: json['food_id'].toString(),
      foodName: json['food_name'],
      foodType: json['food_type'],
      foodUrl: json['food_url'],
    );
  }
}
