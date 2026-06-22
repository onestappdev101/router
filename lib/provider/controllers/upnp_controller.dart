import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/upnp_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class UpnpController extends ChangeNotifier {
  AppState _state = AppState.idle;
  UpnpModel? _config;
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  UpnpModel? get config => _config;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchConfig(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _config = await repository.getUpnp(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
      _config ??= UpnpModel.defaults();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> setEnabled(
    DashboardRepository repository,
    SessionModel session,
    bool enabled,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.setUpnpEnabled(session.baseUrl, session, enabled);
      _successMessage = enabled ? 'UPnP enabled successfully.' : 'UPnP disabled successfully.';
      await fetchConfig(repository, session); // Refresh UPnP status & port mapping table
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
