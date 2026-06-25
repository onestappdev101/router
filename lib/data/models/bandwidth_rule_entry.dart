class BandwidthRuleEntry {
  final int id;
  final String startIp;
  final String endIp;
  final int startPort;
  final int endPort;
  final int protocol;
  final int minUp;
  final int maxUp;
  final int minDown;
  final int maxDown;
  final bool enabled;

  const BandwidthRuleEntry({
    required this.id,
    required this.startIp,
    required this.endIp,
    required this.startPort,
    required this.endPort,
    required this.protocol,
    required this.minUp,
    required this.maxUp,
    required this.minDown,
    required this.maxDown,
    this.enabled = true,
  });

  String get protocolLabel {
    switch (protocol) {
      case 6:
        return 'TCP';
      case 17:
        return 'UDP';
      default:
        return 'ALL';
    }
  }

  String get ipRange => startIp == endIp ? startIp : '$startIp - $endIp';
  String get portRange => startPort == endPort ? '$startPort' : '$startPort - $endPort';
}
