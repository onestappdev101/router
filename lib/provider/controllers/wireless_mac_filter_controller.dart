import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/wireless_mac_filter_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class WirelessMacFilterController extends ChangeNotifier {
  AppState _state = AppState.idle;
  WirelessMacFilterModel? _config;
  String? _error;
  bool _isSaving = false;

  AppState get state => _state;
  WirelessMacFilterModel? get config => _config;
  String? get error => _error;
  bool get isSaving => _isSaving;

  Future<void> fetchConfig(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();

    try {
      _config = await repository.getWirelessMacFilter(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveRule(
    DashboardRepository repository,
    SessionModel session,
    bool enabled,
    int ruleIndex,
  ) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await repository.saveWirelessMacFilterRule(session.baseUrl, session, enabled, ruleIndex);
      if (_config != null) {
        _config = _config!.copyWith(enabled: enabled, ruleIndex: ruleIndex);
      }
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

  Future<bool> addEntry(
    DashboardRepository repository,
    SessionModel session,
    MacFilterEntry entry,
  ) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await repository.addWirelessMacFilterEntry(session.baseUrl, session, entry);
      // Refresh list
      _config = await repository.getWirelessMacFilter(session.baseUrl, session);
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

  Future<bool> deleteEntry(
    DashboardRepository repository,
    SessionModel session,
    String macAddress,
  ) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await repository.deleteWirelessMacFilterEntry(session.baseUrl, session, macAddress);
      // Refresh list
      _config = await repository.getWirelessMacFilter(session.baseUrl, session);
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
