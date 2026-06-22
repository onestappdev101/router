class RouterInfoModel {
  final String ip;
  final String? brand;
  final String? model;
  final String? firmware;
  final String? confidence;
  final String? discoveryMethod;
  final String? driverName;
  final bool isLimitedMode;

  const RouterInfoModel({
    required this.ip,
    this.brand,
    this.model,
    this.firmware,
    this.confidence,
    this.discoveryMethod,
    this.driverName,
    this.isLimitedMode = false,
  });

  factory RouterInfoModel.fromJson(Map<String, dynamic> json) {
    return RouterInfoModel(
      ip: json['ip'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      firmware: json['firmware'] as String?,
      confidence: json['confidence'] as String?,
      discoveryMethod: json['discovery_method'] as String?,
      driverName: json['driver_name'] as String?,
      isLimitedMode: json['is_limited_mode'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'ip': ip,
        'brand': brand,
        'model': model,
        'firmware': firmware,
        'confidence': confidence,
        'discovery_method': discoveryMethod,
        'driver_name': driverName,
        'is_limited_mode': isLimitedMode,
      };

  String get displayName {
    if (brand != null && model != null) return '$brand $model';
    if (brand != null) return brand!;
    return 'Unknown Router ($ip)';
  }
}
