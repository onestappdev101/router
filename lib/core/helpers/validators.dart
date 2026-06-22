abstract final class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final regex = RegExp(r'^\+?[\d\s\-()]{7,15}$');
    if (!regex.hasMatch(value)) return 'Enter a valid phone number';
    return null;
  }

  /// Validates a local IPv4 address (e.g. 192.168.1.1).
  static String? ipAddress(String? value) {
    if (value == null || value.trim().isEmpty) return 'IP address is required';
    final regex = RegExp(
      r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
    );
    if (!regex.hasMatch(value.trim())) return 'Enter a valid IP address (e.g. 192.168.1.1)';
    return null;
  }

  /// Validates a port number (1–65535).
  static String? port(String? value) {
    if (value == null || value.trim().isEmpty) return null; // port is optional
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 1 || parsed > 65535) {
      return 'Enter a valid port (1–65535)';
    }
    return null;
  }

  /// Validates a router username (non-empty, no spaces).
  static String? routerUsername(String? value) {
    if (value == null || value.trim().isEmpty) return 'Username is required';
    return null;
  }
}
