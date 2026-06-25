import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_state.dart';
import 'package:onest_router_solution/data/models/ddns_config.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/repositories/dashboard_repository.dart';

class DdnsController extends ChangeNotifier {
  AppState _state = AppState.idle;
  DdnsConfig _config = const DdnsConfig();
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  DdnsConfig get config => _config;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchConfig(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _config = await repository.getDdnsConfig(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveConfig(DashboardRepository repository, SessionModel session, DdnsConfig config) async {
    return _save(
      () => repository.saveDdnsConfig(session.baseUrl, session, config),
      'DDNS configuration saved.',
      () => fetchConfig(repository, session),
    );
  }

  Future<bool> login(DashboardRepository repository, SessionModel session, DdnsConfig config) async {
    return _save(
      () => repository.loginDdns(session.baseUrl, session, config),
      'DDNS login successful.',
      () => fetchConfig(repository, session),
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
