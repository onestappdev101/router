class WanInfoModel {
  final String? wanIp;
  final String? gateway;
  final String? dns1;
  final String? dns2;
  final String? connectionType;
  final bool? connected;
  final String? uptime;
  final String? downloadSpeed;
  final String? uploadSpeed;

  const WanInfoModel({
    this.wanIp,
    this.gateway,
    this.dns1,
    this.dns2,
    this.connectionType,
    this.connected,
    this.uptime,
    this.downloadSpeed,
    this.uploadSpeed,
  });

  // Getters for UI compatibility
  bool? get isConnected => connected;
  String? get ipAddress => wanIp;

  factory WanInfoModel.fromJson(Map<String, dynamic> json) {
    return WanInfoModel(
      wanIp: json['wanIp'] as String?,
      gateway: json['gateway'] as String?,
      dns1: json['dns1'] as String?,
      dns2: json['dns2'] as String?,
      connectionType: json['connectionType'] as String?,
      connected: json['connected'] as bool?,
      uptime: json['uptime'] as String?,
      downloadSpeed: json['downloadSpeed'] as String?,
      uploadSpeed: json['uploadSpeed'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wanIp': wanIp,
      'gateway': gateway,
      'dns1': dns1,
      'dns2': dns2,
      'connectionType': connectionType,
      'connected': connected,
      'uptime': uptime,
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
    };
  }

  @override
  String toString() =>
      'WanInfoModel(wanIp: $wanIp, connectionType: $connectionType, connected: $connected, downloadSpeed: $downloadSpeed, uploadSpeed: $uploadSpeed)';
}
