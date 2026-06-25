class ArpEntry {
  final int flag;
  final String mac;
  final String ip;

  const ArpEntry({
    required this.flag,
    required this.mac,
    required this.ip,
  });

  bool get isBound => flag == 1;
  String get statusLabel => isBound ? 'Bound' : 'Unbound';
}
