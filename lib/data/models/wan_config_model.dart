class WanConfigModel {
  final String ipAddress;
  final String subnetMask;
  final String gateway;
  final int mtu;
  final bool useStaticDns;
  final String primaryDns;
  final String secondaryDns;
  final String hostName;

  const WanConfigModel({
    required this.ipAddress,
    required this.subnetMask,
    required this.gateway,
    required this.mtu,
    required this.useStaticDns,
    required this.primaryDns,
    required this.secondaryDns,
    required this.hostName,
  });

  factory WanConfigModel.fromJson(Map<String, dynamic> json) {
    return WanConfigModel(
      ipAddress: json['ipAddress'] as String? ?? '',
      subnetMask: json['subnetMask'] as String? ?? '',
      gateway: json['gateway'] as String? ?? '',
      mtu: json['mtu'] as int? ?? 1500,
      useStaticDns: json['useStaticDns'] as bool? ?? false,
      primaryDns: json['primaryDns'] as String? ?? '',
      secondaryDns: json['secondaryDns'] as String? ?? '',
      hostName: json['hostName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ipAddress': ipAddress,
      'subnetMask': subnetMask,
      'gateway': gateway,
      'mtu': mtu,
      'useStaticDns': useStaticDns,
      'primaryDns': primaryDns,
      'secondaryDns': secondaryDns,
      'hostName': hostName,
    };
  }

  WanConfigModel copyWith({
    String? ipAddress,
    String? subnetMask,
    String? gateway,
    int? mtu,
    bool? useStaticDns,
    String? primaryDns,
    String? secondaryDns,
    String? hostName,
  }) {
    return WanConfigModel(
      ipAddress: ipAddress ?? this.ipAddress,
      subnetMask: subnetMask ?? this.subnetMask,
      gateway: gateway ?? this.gateway,
      mtu: mtu ?? this.mtu,
      useStaticDns: useStaticDns ?? this.useStaticDns,
      primaryDns: primaryDns ?? this.primaryDns,
      secondaryDns: secondaryDns ?? this.secondaryDns,
      hostName: hostName ?? this.hostName,
    );
  }
}
