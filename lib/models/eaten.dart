import 'nutritional_content.dart';

class Eaten {
  final String foodNameSingular;
  final String foodNamePlural;
  final String singularDescription;
  final String pluralDescription;
  final double units;
  final String metricDescription;
  final double totalMetricAmount;
  final double perUnitMetricAmount;
  final TotalNutritionalContent totalNutritionalContent;

  Eaten({
    required this.foodNameSingular,
    required this.foodNamePlural,
    required this.singularDescription,
    required this.pluralDescription,
    required this.units,
    required this.metricDescription,
    required this.totalMetricAmount,
    required this.perUnitMetricAmount,
    required this.totalNutritionalContent,
  });

  factory Eaten.fromJson(Map<String, dynamic> json) {
    return Eaten(
      foodNameSingular: json['food_name_singular'] ?? '',
      foodNamePlural: json['food_name_plural'] ?? '',
      singularDescription: json['singular_description'] ?? '',
      pluralDescription: json['plural_description'] ?? '',
      units: (json['units'] as num).toDouble(),
      metricDescription: json['metric_description'] ?? '',
      totalMetricAmount: (json['total_metric_amount'] as num).toDouble(),
      perUnitMetricAmount: (json['per_unit_metric_amount'] as num).toDouble(),
      totalNutritionalContent: TotalNutritionalContent.fromJson(json['total_nutritional_content']),
    );
  }
}
