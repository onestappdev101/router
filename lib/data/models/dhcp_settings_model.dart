/// Model representing DHCP server settings.
///
/// Parsed from the `DHCPPara` JS array on `/userRpm/LanDhcpServerRpm.htm`:
/// Index 0 – dhcpServerEnabled (1=on, 0=off)
/// Index 1 – startIp
/// Index 2 – endIp
/// Index 3 – leaseDuration (minutes)
/// Index 4 – gateway
/// Index 5 – domain
/// Index 6 – primaryDns
/// Index 7 – secondaryDns
class DhcpSettingsModel {
  final bool dhcpServerEnabled;
  final String startIp;
  final String endIp;
  final int leaseDuration;
  final String gateway;
  final String domain;
  final String primaryDns;
  final String secondaryDns;

  const DhcpSettingsModel({
    required this.dhcpServerEnabled,
    required this.startIp,
    required this.endIp,
    required this.leaseDuration,
    required this.gateway,
    required this.domain,
    required this.primaryDns,
    required this.secondaryDns,
  });

  DhcpSettingsModel copyWith({
    bool? dhcpServerEnabled,
    String? startIp,
    String? endIp,
    int? leaseDuration,
    String? gateway,
    String? domain,
    String? primaryDns,
    String? secondaryDns,
  }) {
    return DhcpSettingsModel(
      dhcpServerEnabled: dhcpServerEnabled ?? this.dhcpServerEnabled,
      startIp: startIp ?? this.startIp,
      endIp: endIp ?? this.endIp,
      leaseDuration: leaseDuration ?? this.leaseDuration,
      gateway: gateway ?? this.gateway,
      domain: domain ?? this.domain,
      primaryDns: primaryDns ?? this.primaryDns,
      secondaryDns: secondaryDns ?? this.secondaryDns,
    );
  }

  factory DhcpSettingsModel.defaults() => const DhcpSettingsModel(
        dhcpServerEnabled: true,
        startIp: '192.168.0.100',
        endIp: '192.168.0.199',
        leaseDuration: 120,
        gateway: '192.168.0.1',
        domain: '',
        primaryDns: '0.0.0.0',
        secondaryDns: '0.0.0.0',
      );
}
