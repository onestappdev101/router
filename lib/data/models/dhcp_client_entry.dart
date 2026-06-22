/// Represents a single DHCP client lease entry.
///
/// Parsed from `DHCPDynList` JS array on `/userRpm/AssignedIpAddrListRpm.htm`.
/// Each entry is a group of 4 values: hostname, mac, ip, expires.
class DhcpClientEntry {
  final String hostname;
  final String macAddress;
  final String ipAddress;
  final String leaseExpires;

  const DhcpClientEntry({
    required this.hostname,
    required this.macAddress,
    required this.ipAddress,
    required this.leaseExpires,
  });
}
