class WirelessSettingsModel {
  final String ssid;
  final int regionIndex;
  final int txPowerIndex;
  final int channelIndex; // 15 = Auto
  final int modeIndex;
  final int chanWidthIndex;
  final int rateIndex;
  final bool broadcastEnabled;

  const WirelessSettingsModel({
    required this.ssid,
    required this.regionIndex,
    required this.txPowerIndex,
    required this.channelIndex,
    required this.modeIndex,
    required this.chanWidthIndex,
    required this.rateIndex,
    required this.broadcastEnabled,
  });

  factory WirelessSettingsModel.fromJson(Map<String, dynamic> json) {
    return WirelessSettingsModel(
      ssid: json['ssid'] as String? ?? '',
      regionIndex: json['regionIndex'] as int? ?? 94,
      txPowerIndex: json['txPowerIndex'] as int? ?? 1,
      channelIndex: json['channelIndex'] as int? ?? 15,
      modeIndex: json['modeIndex'] as int? ?? 5,
      chanWidthIndex: json['chanWidthIndex'] as int? ?? 2,
      rateIndex: json['rateIndex'] as int? ?? 71,
      broadcastEnabled: json['broadcastEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ssid': ssid,
      'regionIndex': regionIndex,
      'txPowerIndex': txPowerIndex,
      'channelIndex': channelIndex,
      'modeIndex': modeIndex,
      'chanWidthIndex': chanWidthIndex,
      'rateIndex': rateIndex,
      'broadcastEnabled': broadcastEnabled,
    };
  }

  WirelessSettingsModel copyWith({
    String? ssid,
    int? regionIndex,
    int? txPowerIndex,
    int? channelIndex,
    int? modeIndex,
    int? chanWidthIndex,
    int? rateIndex,
    bool? broadcastEnabled,
  }) {
    return WirelessSettingsModel(
      ssid: ssid ?? this.ssid,
      regionIndex: regionIndex ?? this.regionIndex,
      txPowerIndex: txPowerIndex ?? this.txPowerIndex,
      channelIndex: channelIndex ?? this.channelIndex,
      modeIndex: modeIndex ?? this.modeIndex,
      chanWidthIndex: chanWidthIndex ?? this.chanWidthIndex,
      rateIndex: rateIndex ?? this.rateIndex,
      broadcastEnabled: broadcastEnabled ?? this.broadcastEnabled,
    );
  }
}
