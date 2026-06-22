class FingerprintResultModel {
  final String brand;
  final String? model;
  final String? firmware;
  final String confidence;
  final bool isAxSeries;

  const FingerprintResultModel({
    required this.brand,
    this.model,
    this.firmware,
    required this.confidence,
    this.isAxSeries = false,
  });

  factory FingerprintResultModel.fromJson(Map<String, dynamic> json) {
    return FingerprintResultModel(
      brand: json['brand'] as String? ?? 'unknown',
      model: json['model'] as String?,
      firmware: json['firmware'] as String?,
      confidence: json['confidence'] as String? ?? 'none',
      isAxSeries: json['isAxSeries'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'model': model,
      'firmware': firmware,
      'confidence': confidence,
      'isAxSeries': isAxSeries,
    };
  }

  @override
  String toString() =>
      'FingerprintResultModel(brand: $brand, model: $model, firmware: $firmware, confidence: $confidence, isAxSeries: $isAxSeries)';
}
