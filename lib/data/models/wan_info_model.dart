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
  
  // LAN status fields
  final String? lanMac;
  final String? lanIp;
  final String? lanSubnetMask;
  
  // Router metadata
  final String? hardwareVersion;
  
  // WAN specific additionals
  final String? wanMac;
  final String? subnetMask; // WAN subnet mask
  
  // Traffic statistics
  final String? bytesReceived;
  final String? bytesSent;
  final String? packetsReceived;
  final String? packetsSent;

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
    this.lanMac,
    this.lanIp,
    this.lanSubnetMask,
    this.hardwareVersion,
    this.wanMac,
    this.subnetMask,
    this.bytesReceived,
    this.bytesSent,
    this.packetsReceived,
    this.packetsSent,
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
      lanMac: json['lanMac'] as String?,
      lanIp: json['lanIp'] as String?,
      lanSubnetMask: json['lanSubnetMask'] as String?,
      hardwareVersion: json['hardwareVersion'] as String?,
      wanMac: json['wanMac'] as String?,
      subnetMask: json['subnetMask'] as String?,
      bytesReceived: json['bytesReceived'] as String?,
      bytesSent: json['bytesSent'] as String?,
      packetsReceived: json['packetsReceived'] as String?,
      packetsSent: json['packetsSent'] as String?,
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
      'lanMac': lanMac,
      'lanIp': lanIp,
      'lanSubnetMask': lanSubnetMask,
      'hardwareVersion': hardwareVersion,
      'wanMac': wanMac,
      'subnetMask': subnetMask,
      'bytesReceived': bytesReceived,
      'bytesSent': bytesSent,
      'packetsReceived': packetsReceived,
      'packetsSent': packetsSent,
    };
  }

  @override
  String toString() =>
      'WanInfoModel(wanIp: $wanIp, connectionType: $connectionType, connected: $connected, downloadSpeed: $downloadSpeed, uploadSpeed: $uploadSpeed, bytesReceived: $bytesReceived, bytesSent: $bytesSent)';
}
