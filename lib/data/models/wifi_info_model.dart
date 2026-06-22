class WifiInfoModel {
  final String? ssid;
  final String? password;
  final String? securityMode;
  final String? channel;
  final String? band;
  final bool? enabled;
  final String? mode;
  final String? channelWidth;
  final String? maxTxRate;
  final String? wirelessMac;
  final String? wdsStatus;
  final bool? wirelessRadio;

  const WifiInfoModel({
    this.ssid,
    this.password,
    this.securityMode,
    this.channel,
    this.band,
    this.enabled,
    this.mode,
    this.channelWidth,
    this.maxTxRate,
    this.wirelessMac,
    this.wdsStatus,
    this.wirelessRadio,
  });

  factory WifiInfoModel.fromJson(Map<String, dynamic> json) {
    return WifiInfoModel(
      ssid: json['ssid'] as String?,
      password: json['password'] as String?,
      securityMode: json['securityMode'] as String?,
      channel: json['channel'] as String?,
      band: json['band'] as String?,
      enabled: json['enabled'] as bool?,
      mode: json['mode'] as String?,
      channelWidth: json['channelWidth'] as String?,
      maxTxRate: json['maxTxRate'] as String?,
      wirelessMac: json['wirelessMac'] as String?,
      wdsStatus: json['wdsStatus'] as String?,
      wirelessRadio: json['wirelessRadio'] as bool?,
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
      'mode': mode,
      'channelWidth': channelWidth,
      'maxTxRate': maxTxRate,
      'wirelessMac': wirelessMac,
      'wdsStatus': wdsStatus,
      'wirelessRadio': wirelessRadio,
    };
  }

  WifiInfoModel copyWith({
    String? ssid,
    String? password,
    String? securityMode,
    String? channel,
    String? band,
    bool? enabled,
    String? mode,
    String? channelWidth,
    String? maxTxRate,
    String? wirelessMac,
    String? wdsStatus,
    bool? wirelessRadio,
  }) {
    return WifiInfoModel(
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      securityMode: securityMode ?? this.securityMode,
      channel: channel ?? this.channel,
      band: band ?? this.band,
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      channelWidth: channelWidth ?? this.channelWidth,
      maxTxRate: maxTxRate ?? this.maxTxRate,
      wirelessMac: wirelessMac ?? this.wirelessMac,
      wdsStatus: wdsStatus ?? this.wdsStatus,
      wirelessRadio: wirelessRadio ?? this.wirelessRadio,
    );
  }

  @override
  String toString() =>
      'WifiInfoModel(ssid: $ssid, band: $band, channel: $channel, securityMode: $securityMode, enabled: $enabled, mode: $mode, channelWidth: $channelWidth, maxTxRate: $maxTxRate, wirelessMac: $wirelessMac, wdsStatus: $wdsStatus, wirelessRadio: $wirelessRadio)';
}
