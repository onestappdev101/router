class LanConfigModel {
  final String macAddress;
  final String ipAddress;
  final int subnetMaskIndex; // 0=255.0.0.0, 1=255.255.0.0, 2=255.255.255.0, 3=Other Mask
  final String customSubnetMask;

  const LanConfigModel({
    required this.macAddress,
    required this.ipAddress,
    required this.subnetMaskIndex,
    required this.customSubnetMask,
  });

  factory LanConfigModel.fromJson(Map<String, dynamic> json) {
    return LanConfigModel(
      macAddress: json['macAddress'] as String? ?? '',
      ipAddress: json['ipAddress'] as String? ?? '',
      subnetMaskIndex: json['subnetMaskIndex'] as int? ?? 2,
      customSubnetMask: json['customSubnetMask'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'subnetMaskIndex': subnetMaskIndex,
      'customSubnetMask': customSubnetMask,
    };
  }

  LanConfigModel copyWith({
    String? macAddress,
    String? ipAddress,
    int? subnetMaskIndex,
    String? customSubnetMask,
  }) {
    return LanConfigModel(
      macAddress: macAddress ?? this.macAddress,
      ipAddress: ipAddress ?? this.ipAddress,
      subnetMaskIndex: subnetMaskIndex ?? this.subnetMaskIndex,
      customSubnetMask: customSubnetMask ?? this.customSubnetMask,
    );
  }
}
