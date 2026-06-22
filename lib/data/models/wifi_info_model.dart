class WifiInfoModel {
  final String? ssid;
  final String? password;
  final String? securityMode;
  final String? channel;
  final String? band;
  final bool? enabled;

  const WifiInfoModel({
    this.ssid,
    this.password,
    this.securityMode,
    this.channel,
    this.band,
    this.enabled,
  });

  factory WifiInfoModel.fromJson(Map<String, dynamic> json) {
    return WifiInfoModel(
      ssid: json['ssid'] as String?,
      password: json['password'] as String?,
      securityMode: json['securityMode'] as String?,
      channel: json['channel'] as String?,
      band: json['band'] as String?,
      enabled: json['enabled'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ssid': ssid,
      'password': password,
      'securityMode': securityMode,
      'channel': channel,
      'band': band,
      'enabled': enabled,
    };
  }

  WifiInfoModel copyWith({
    String? ssid,
    String? password,
    String? securityMode,
    String? channel,
    String? band,
    bool? enabled,
  }) {
    return WifiInfoModel(
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      securityMode: securityMode ?? this.securityMode,
      channel: channel ?? this.channel,
      band: band ?? this.band,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  String toString() =>
      'WifiInfoModel(ssid: $ssid, band: $band, channel: $channel, securityMode: $securityMode, enabled: $enabled)';
}
