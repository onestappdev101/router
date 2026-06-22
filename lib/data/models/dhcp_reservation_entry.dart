/// Represents a single DHCP static IP (address reservation) entry.
///
/// Parsed from `dhcpList` JS array on `/userRpm/FixMapCfgRpm.htm`.
/// Each entry is a group of 3 values: mac, ip, enabled (1/0).
class DhcpReservationEntry {
  final String macAddress;
  final String ipAddress;
  final bool enabled;

  const DhcpReservationEntry({
    required this.macAddress,
    required this.ipAddress,
    required this.enabled,
  });

  DhcpReservationEntry copyWith({
    String? macAddress,
    String? ipAddress,
    bool? enabled,
  }) {
    return DhcpReservationEntry(
      macAddress: macAddress ?? this.macAddress,
      ipAddress: ipAddress ?? this.ipAddress,
      enabled: enabled ?? this.enabled,
    );
  }
}
