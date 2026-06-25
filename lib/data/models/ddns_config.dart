class DdnsConfig {
  final String username;
  final String password;
  final int provider;
  final bool active;

  const DdnsConfig({
    this.username = '',
    this.password = '',
    this.provider = 3,
    this.active = false,
  });

  String get providerLabel {
    switch (provider) {
      case 0:
        return 'DynDNS';
      case 1:
        return 'NO-IP';
      case 2:
        return 'ORAY';
      case 3:
        return 'NO-IP (Alternative)';
      default:
        return 'Unknown';
    }
  }
}
