class AcTargetEntry {
  final int type; // 1=IP Address, 2=Domain Name
  final String name;
  final String description;
  final String ipStart;
  final String ipEnd;
  final int portStart;
  final int portEnd;
  final int protocol; // 0=ALL, 6=TCP, 17=UDP

  const AcTargetEntry({
    required this.type,
    required this.name,
    required this.description,
    required this.ipStart,
    required this.ipEnd,
    this.portStart = 1,
    this.portEnd = 65535,
    this.protocol = 0,
  });

  String get typeLabel => type == 1 ? 'IP Address' : 'Domain Name';

  String get ipLabel => ipStart == ipEnd ? ipStart : '$ipStart - $ipEnd';

  String get portLabel => portStart == 1 && portEnd == 65535
      ? 'All ports'
      : portStart == portEnd
          ? '$portStart'
          : '$portStart - $portEnd';

  String get protocolLabel {
    switch (protocol) {
      case 0:
        return 'ALL';
      case 6:
        return 'TCP';
      case 17:
        return 'UDP';
      default:
        return 'ALL';
    }
  }
}
