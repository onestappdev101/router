class WirelessAdvancedModel {
  final int beaconInterval;
  final int rtsThreshold;
  final int fragmentationThreshold;
  final int dtimInterval;
  final bool wmmEnabled;
  final bool shortGiEnabled;
  final bool apIsolationEnabled;

  const WirelessAdvancedModel({
    required this.beaconInterval,
    required this.rtsThreshold,
    required this.fragmentationThreshold,
    required this.dtimInterval,
    required this.wmmEnabled,
    required this.shortGiEnabled,
    required this.apIsolationEnabled,
  });

  factory WirelessAdvancedModel.fromJson(Map<String, dynamic> json) {
    return WirelessAdvancedModel(
      beaconInterval: json['beaconInterval'] as int? ?? 100,
      rtsThreshold: json['rtsThreshold'] as int? ?? 2346,
      fragmentationThreshold: json['fragmentationThreshold'] as int? ?? 2346,
      dtimInterval: json['dtimInterval'] as int? ?? 1,
      wmmEnabled: json['wmmEnabled'] as bool? ?? true,
      shortGiEnabled: json['shortGiEnabled'] as bool? ?? true,
      apIsolationEnabled: json['apIsolationEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'beaconInterval': beaconInterval,
      'rtsThreshold': rtsThreshold,
      'fragmentationThreshold': fragmentationThreshold,
      'dtimInterval': dtimInterval,
      'wmmEnabled': wmmEnabled,
      'shortGiEnabled': shortGiEnabled,
      'apIsolationEnabled': apIsolationEnabled,
    };
  }

  WirelessAdvancedModel copyWith({
    int? beaconInterval,
    int? rtsThreshold,
    int? fragmentationThreshold,
    int? dtimInterval,
    bool? wmmEnabled,
    bool? shortGiEnabled,
    bool? apIsolationEnabled,
  }) {
    return WirelessAdvancedModel(
      beaconInterval: beaconInterval ?? this.beaconInterval,
      rtsThreshold: rtsThreshold ?? this.rtsThreshold,
      fragmentationThreshold: fragmentationThreshold ?? this.fragmentationThreshold,
      dtimInterval: dtimInterval ?? this.dtimInterval,
      wmmEnabled: wmmEnabled ?? this.wmmEnabled,
      shortGiEnabled: shortGiEnabled ?? this.shortGiEnabled,
      apIsolationEnabled: apIsolationEnabled ?? this.apIsolationEnabled,
    );
  }
}
