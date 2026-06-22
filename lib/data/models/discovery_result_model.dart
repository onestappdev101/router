class DiscoveryResultModel {
  final bool success;
  final String? gateway;
  final String? method;
  final String? error;

  const DiscoveryResultModel({
    required this.success,
    this.gateway,
    this.method,
    this.error,
  });

  factory DiscoveryResultModel.fromJson(Map<String, dynamic> json) {
    return DiscoveryResultModel(
      success: json['success'] as bool? ?? false,
      gateway: json['gateway'] as String?,
      method: json['method'] as String?,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'gateway': gateway,
      'method': method,
      'error': error,
    };
  }

  @override
  String toString() =>
      'DiscoveryResultModel(success: $success, gateway: $gateway, method: $method, error: $error)';
}
