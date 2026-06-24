class StaticRouteEntry {
  final String ip;
  final String mask;
  final String gateway;
  final bool enabled;

  const StaticRouteEntry({
    required this.ip,
    required this.mask,
    required this.gateway,
    this.enabled = true,
  });

  String get statusLabel => enabled ? 'Enabled' : 'Disabled';
}
