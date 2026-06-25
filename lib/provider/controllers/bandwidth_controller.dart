import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_state.dart';
import 'package:onest_router_solution/data/models/bandwidth_rule_entry.dart';
import 'package:onest_router_solution/data/models/bandwidth_settings.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/repositories/dashboard_repository.dart';

class BandwidthController extends ChangeNotifier {
  AppState _state = AppState.idle;
  AppState _rulesState = AppState.idle;
  BandwidthSettings _settings = const BandwidthSettings();
  List<BandwidthRuleEntry> _rules = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;
  int _currentTabIndex = 0;

  AppState get state => _state;
  AppState get rulesState => _rulesState;
  BandwidthSettings get settings => _settings;
  List<BandwidthRuleEntry> get rules => _rules;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;
  int get currentTabIndex => _currentTabIndex;

  set currentTabIndex(int value) {
    _currentTabIndex = value;
    notifyListeners();
  }

  Future<void> fetchSettings(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _settings = await repository.getBandwidthSettings(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchRules(DashboardRepository repository, SessionModel session) async {
    _rulesState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _rules = await repository.getBandwidthRules(session.baseUrl, session);
      _rulesState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _rulesState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveSettings(
    DashboardRepository repository,
    SessionModel session,
    BandwidthSettings settings,
  ) async {
    return _save(
      () => repository.saveBandwidthSettings(session.baseUrl, session, settings),
      'Bandwidth settings saved.',
      () => fetchSettings(repository, session),
    );
  }

  Future<bool> saveRule(
    DashboardRepository repository,
    SessionModel session,
    BandwidthRuleEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveBandwidthRule(session.baseUrl, session, entry, index: index),
      'Rule saved successfully.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> deleteRule(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    return _save(
      () => repository.deleteBandwidthRule(session.baseUrl, session, index),
      'Rule deleted.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> deleteAllRules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllBandwidthRules(session.baseUrl, session),
      'All rules deleted.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> toggleRule(
    DashboardRepository repository,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    return _save(
      () => repository.enableBandwidthRule(session.baseUrl, session, id: id, enabled: enabled),
      enabled ? 'Rule enabled.' : 'Rule disabled.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> _save(
    Future<void> Function() action,
    String successMsg,
    Future<void> Function() refresh,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await action();
      _successMessage = successMsg;
      await refresh();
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
