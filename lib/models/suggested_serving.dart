class SuggestedServing {
  final int servingId;
  final String servingDescription;
  final String? customServingDescription;
  final String? metricServingDescription;
  final double? metricMeasureAmount;
  final String? numberOfUnits;

  SuggestedServing({
    required this.servingId,
    required this.servingDescription,
    this.customServingDescription,
    this.metricServingDescription,
    this.metricMeasureAmount,
    this.numberOfUnits,
  });

  factory SuggestedServing.fromJson(Map<String, dynamic> json) {
    return SuggestedServing(
      servingId: json['serving_id'],
      servingDescription: json['serving_description'],
      customServingDescription: json['custom_serving_description'],
      metricServingDescription: json['metric_serving_description'],
      metricMeasureAmount: json['metric_measure_amount'] != null 
          ? (json['metric_measure_amount'] as num).toDouble() 
          : null,
      numberOfUnits: json['number_of_units']?.toString(),
    );
  }
}
