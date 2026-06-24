class AcHostEntry {
  final int type; // 1=IP Address, 2=MAC Address
  final String name;
  final String ipStart;
  final String ipEnd;
  final String macAddress; // empty when type=1

  const AcHostEntry({
    required this.type,
    required this.name,
    required this.ipStart,
    required this.ipEnd,
    this.macAddress = '',
  });

  String get typeLabel => type == 1 ? 'IP Address' : 'MAC Address';

  String get addressLabel {
    if (type == 1) {
      return ipStart == ipEnd ? ipStart : '$ipStart - $ipEnd';
    }
    return macAddress;
  }
}
