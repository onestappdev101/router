class WirelessSecurityModel {
  final int secTypeIndex; // 0=Disabled, 3=WPA-PSK/WPA2-PSK Personal, 1=WEP, 2=WPA/WPA2 Enterprise
  final int pskSecOpt;   // 1=Auto, 2=WPA-PSK, 3=WPA2-PSK
  final int pskCipher;   // 1=Auto, 2=TKIP, 3=AES
  final String password;
  final int groupKeyUpdatePeriod;

  const WirelessSecurityModel({
    required this.secTypeIndex,
    required this.pskSecOpt,
    required this.pskCipher,
    required this.password,
    required this.groupKeyUpdatePeriod,
  });

  factory WirelessSecurityModel.fromJson(Map<String, dynamic> json) {
    return WirelessSecurityModel(
      secTypeIndex: json['secTypeIndex'] as int? ?? 3,
      pskSecOpt: json['pskSecOpt'] as int? ?? 3,
      pskCipher: json['pskCipher'] as int? ?? 1,
      password: json['password'] as String? ?? '',
      groupKeyUpdatePeriod: json['groupKeyUpdatePeriod'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'secTypeIndex': secTypeIndex,
      'pskSecOpt': pskSecOpt,
      'pskCipher': pskCipher,
      'password': password,
      'groupKeyUpdatePeriod': groupKeyUpdatePeriod,
    };
  }

  WirelessSecurityModel copyWith({
    int? secTypeIndex,
    int? pskSecOpt,
    int? pskCipher,
    String? password,
    int? groupKeyUpdatePeriod,
  }) {
    return WirelessSecurityModel(
      secTypeIndex: secTypeIndex ?? this.secTypeIndex,
      pskSecOpt: pskSecOpt ?? this.pskSecOpt,
      pskCipher: pskCipher ?? this.pskCipher,
      password: password ?? this.password,
      groupKeyUpdatePeriod: groupKeyUpdatePeriod ?? this.groupKeyUpdatePeriod,
    );
  }
}
