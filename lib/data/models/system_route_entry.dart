class SystemRouteEntry {
  final String destination;
  final String netmask;
  final String gateway;
  final String interface_;

  const SystemRouteEntry({
    required this.destination,
    required this.netmask,
    required this.gateway,
    required this.interface_,
  });
}
