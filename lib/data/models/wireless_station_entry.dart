class WirelessStationEntry {
  final String macAddress;
  final String status;
  final int packetsSent;
  final int packetsReceived;

  const WirelessStationEntry({
    required this.macAddress,
    required this.status,
    required this.packetsSent,
    required this.packetsReceived,
  });

  factory WirelessStationEntry.fromJson(Map<String, dynamic> json) {
    return WirelessStationEntry(
      macAddress: json['macAddress'] as String? ?? '',
      status: json['status'] as String? ?? '',
      packetsSent: json['packetsSent'] as int? ?? 0,
      packetsReceived: json['packetsReceived'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'macAddress': macAddress,
      'status': status,
      'packetsSent': packetsSent,
      'packetsReceived': packetsReceived,
    };
  }

  WirelessStationEntry copyWith({
    String? macAddress,
    String? status,
    int? packetsSent,
    int? packetsReceived,
  }) {
    return WirelessStationEntry(
      macAddress: macAddress ?? this.macAddress,
      status: status ?? this.status,
      packetsSent: packetsSent ?? this.packetsSent,
      packetsReceived: packetsReceived ?? this.packetsReceived,
    );
  }
}
