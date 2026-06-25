class BandwidthSettings {
  final bool enabled;
  final int upBandwidth;
  final int downBandwidth;

  const BandwidthSettings({
    this.enabled = false,
    this.upBandwidth = 512,
    this.downBandwidth = 2048,
  });

  String get statusLabel => enabled ? 'Enabled' : 'Disabled';
}
