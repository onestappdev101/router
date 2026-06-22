/// Model for a single Virtual Server rule entry.
///
/// Parsed from `virServerListPara` JS array on `/userRpm/VirtualServerRpm.htm`.
/// Each group: externalPort, internalPort, ip, protocol (1=ALL,2=TCP,3=UDP), enabled
class VirtualServerEntry {
  final String externalPort;
  final String internalPort;
  final String ipAddress;
  final int protocol; // 1=ALL, 2=TCP, 3=UDP
  final bool enabled;

  const VirtualServerEntry({
    required this.externalPort,
    required this.internalPort,
    required this.ipAddress,
    required this.protocol,
    required this.enabled,
  });

  String get protocolLabel {
    switch (protocol) {
      case 1:
        return 'ALL';
      case 2:
        return 'TCP';
      case 3:
        return 'UDP';
      default:
        return 'ALL';
    }
  }
}
