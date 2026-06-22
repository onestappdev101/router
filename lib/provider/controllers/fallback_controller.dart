import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';

/// ViewModel for Phase 9 — Error & Fallback Handler.
/// Any phase in the pipeline sets the error here when it reaches an unrecoverable state.
class FallbackController extends ChangeNotifier {
  String? _errorCode;
  String? _errorMessage;
  String? _phaseName;
  bool _isManualEntryMode = false;

  // Manual entry form state
  String _manualIp = '';
  String _manualPort = '80';
  String _manualUsername = 'admin';
  String _manualPassword = '';

  String? get errorCode => _errorCode;
  String? get phaseName => _phaseName;
  bool get isManualEntryMode => _isManualEntryMode;
  String get manualIp => _manualIp;
  String get manualPort => _manualPort;
  String get manualUsername => _manualUsername;
  String get manualPassword => _manualPassword;

  bool get hasError => _errorCode != null;

  String get errorMessage {
    if (_errorMessage != null) return _errorMessage!;
    if (_errorCode != null) {
      return AppStrings.errorMessages[_errorCode!] ??
          'An unexpected error occurred (code: $_errorCode)';
    }
    return 'An unexpected error occurred.';
  }

  /// Called by any phase on unrecoverable failure.
  void setError(String errorCode, {String? customMessage}) {
    _errorCode = errorCode;
    _errorMessage = customMessage;
    _phaseName = AppConstants.phaseNames[errorCode] ?? 'Unknown Phase';
    _isManualEntryMode = false;
    notifyListeners();
  }

  void clearError() {
    _errorCode = null;
    _errorMessage = null;
    _phaseName = null;
    _isManualEntryMode = false;
    notifyListeners();
  }

  void showManualEntry() {
    _isManualEntryMode = true;
    notifyListeners();
  }

  void hideManualEntry() {
    _isManualEntryMode = false;
    notifyListeners();
  }

  void setManualIp(String value) {
    _manualIp = value;
    notifyListeners();
  }

  void setManualPort(String value) {
    _manualPort = value;
    notifyListeners();
  }

  void setManualUsername(String value) {
    _manualUsername = value;
    notifyListeners();
  }

  void setManualPassword(String value) {
    _manualPassword = value;
    notifyListeners();
  }

  /// Returns the manual entry URL e.g. http://192.168.1.1:80
  String get manualBaseUrl {
    final port = _manualPort.isNotEmpty && _manualPort != '80'
        ? ':$_manualPort'
        : '';
    return 'http://$_manualIp$port';
  }

  bool get isManualEntryValid =>
      _manualIp.isNotEmpty && _manualUsername.isNotEmpty && _manualPassword.isNotEmpty;
}
