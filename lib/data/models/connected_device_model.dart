class ConnectedDeviceModel {
  final String? hostname;
  final String? macAddress;
  final String? ipAddress;
  final String? connectionType;
  final String? signalStrength;
  final bool? isOnline;

  const ConnectedDeviceModel({
    this.hostname,
    this.macAddress,
    this.ipAddress,
    this.connectionType,
    this.signalStrength,
    this.isOnline,
  });

  factory ConnectedDeviceModel.fromJson(Map<String, dynamic> json) {
    return ConnectedDeviceModel(
      hostname: json['hostname'] as String?,
      macAddress: json['macAddress'] as String?,
      ipAddress: json['ipAddress'] as String?,
      connectionType: json['connectionType'] as String?,
      signalStrength: json['signalStrength'] as String?,
      isOnline: json['isOnline'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hostname': hostname,
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'connectionType': connectionType,
      'signalStrength': signalStrength,
      'isOnline': isOnline,
    };
  }

  @override
  String toString() =>
      'ConnectedDeviceModel(hostname: $hostname, macAddress: $macAddress, ipAddress: $ipAddress, isOnline: $isOnline)';
}
