class BindingEntry {
  final int id;
  final String mac;
  final String ip;
  final bool enabled;

  const BindingEntry({
    required this.id,
    required this.mac,
    required this.ip,
    this.enabled = true,
  });

  String get statusLabel => enabled ? 'Enabled' : 'Disabled';
}
