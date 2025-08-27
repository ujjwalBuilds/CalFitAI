class TotalNutritionalContent {
  final String calories;
  final String carbohydrate;
  final String protein;
  final String fat;
  final String? saturatedFat;
  final String? fiber;
  final String? sugar;
  final String? sodium;

  TotalNutritionalContent({
    required this.calories,
    required this.carbohydrate,
    required this.protein,
    required this.fat,
    this.saturatedFat,
    this.fiber,
    this.sugar,
    this.sodium,
  });

  factory TotalNutritionalContent.fromJson(Map<String, dynamic> json) {
    return TotalNutritionalContent(
      calories: json['calories'].toString(),
      carbohydrate: json['carbohydrate'].toString(),
      protein: json['protein'].toString(),
      fat: json['fat'].toString(),
      saturatedFat: json['saturated_fat']?.toString(),
      fiber: json['fiber']?.toString(),
      sugar: json['sugar']?.toString(),
      sodium: json['sodium']?.toString(),
    );
  }
}
