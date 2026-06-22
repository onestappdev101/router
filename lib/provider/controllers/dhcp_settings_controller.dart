import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/dhcp_settings_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class DhcpSettingsController extends ChangeNotifier {
  AppState _state = AppState.idle;
  DhcpSettingsModel? _config;
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  DhcpSettingsModel? get config => _config;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchConfig(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _config = await repository.getDhcpSettings(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
      _config ??= DhcpSettingsModel.defaults();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveConfig(
    DashboardRepository repository,
    SessionModel session,
    DhcpSettingsModel newConfig,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.saveDhcpSettings(session.baseUrl, session, newConfig);
      _config = newConfig;
      _successMessage = 'DHCP settings saved successfully.';
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
