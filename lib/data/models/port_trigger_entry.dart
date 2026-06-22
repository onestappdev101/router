/// Model for a single Port Triggering rule entry.
///
/// Parsed from `specAppList` JS array on `/userRpm/SpecialAppRpm.htm`.
/// Each group: triggerPort, triggerProtocol, incomingPorts, incomingProtocol, enabled
class PortTriggerEntry {
  final String triggerPort;
  final int triggerProtocol; // 1=ALL, 2=TCP, 3=UDP
  final String incomingPorts;
  final int incomingProtocol;
  final bool enabled;

  const PortTriggerEntry({
    required this.triggerPort,
    required this.triggerProtocol,
    required this.incomingPorts,
    required this.incomingProtocol,
    required this.enabled,
  });

  String protocolLabel(int p) {
    switch (p) {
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
