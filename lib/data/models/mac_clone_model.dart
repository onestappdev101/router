class MacCloneModel {
  final String wanMac;
  final String factoryMac;
  final String pcMac;
  final int wanPortCount;

  const MacCloneModel({
    required this.wanMac,
    required this.factoryMac,
    required this.pcMac,
    required this.wanPortCount,
  });

  factory MacCloneModel.fromJson(Map<String, dynamic> json) {
    return MacCloneModel(
      wanMac: json['wanMac'] as String? ?? '',
      factoryMac: json['factoryMac'] as String? ?? '',
      pcMac: json['pcMac'] as String? ?? '',
      wanPortCount: json['wanPortCount'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wanMac': wanMac,
      'factoryMac': factoryMac,
      'pcMac': pcMac,
      'wanPortCount': wanPortCount,
    };
  }

  MacCloneModel copyWith({
    String? wanMac,
    String? factoryMac,
    String? pcMac,
    int? wanPortCount,
  }) {
    return MacCloneModel(
      wanMac: wanMac ?? this.wanMac,
      factoryMac: factoryMac ?? this.factoryMac,
      pcMac: pcMac ?? this.pcMac,
      wanPortCount: wanPortCount ?? this.wanPortCount,
    );
  }
}
