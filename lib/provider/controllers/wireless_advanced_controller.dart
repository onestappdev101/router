import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/wireless_advanced_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class WirelessAdvancedController extends ChangeNotifier {
  AppState _state = AppState.idle;
  WirelessAdvancedModel? _config;
  String? _error;
  bool _isSaving = false;

  AppState get state => _state;
  WirelessAdvancedModel? get config => _config;
  String? get error => _error;
  bool get isSaving => _isSaving;

  Future<void> fetchConfig(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();

    try {
      _config = await repository.getWirelessAdvanced(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveConfig(
    DashboardRepository repository,
    SessionModel session,
    WirelessAdvancedModel newConfig,
  ) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await repository.saveWirelessAdvanced(session.baseUrl, session, newConfig);
      _config = newConfig;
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
}
