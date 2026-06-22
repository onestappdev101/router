import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/parental_control_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class ParentalControlController extends ChangeNotifier {
  AppState _state = AppState.idle;
  ParentalControlConfig? _config;
  List<ParentalControlRule> _rules = [];
  List<Map<String, String>> _lanDevices = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  ParentalControlConfig? get config => _config;
  List<ParentalControlRule> get rules => _rules;
  List<Map<String, String>> get lanDevices => _lanDevices;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchData(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      final configFuture = repository.getParentalControlConfig(session.baseUrl, session);
      final rulesFuture = repository.getParentalControlRules(session.baseUrl, session);
      final lanFuture = repository.getLanDevicesForParentalControl(session.baseUrl, session);

      final results = await Future.wait([configFuture, rulesFuture, lanFuture]);
      
      _config = results[0] as ParentalControlConfig;
      _rules = results[1] as List<ParentalControlRule>;
      _lanDevices = results[2] as List<Map<String, String>>;
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
      _config ??= ParentalControlConfig.defaults();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveConfig(
    DashboardRepository repository,
    SessionModel session,
    ParentalControlConfig newConfig,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.saveParentalControlConfig(session.baseUrl, session, newConfig);
      _config = newConfig;
      _successMessage = 'Parental Control config saved successfully.';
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

  Future<bool> saveRule(
    DashboardRepository repository,
    SessionModel session,
    ParentalControlRule rule, {
    int? index,
  }) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.saveParentalControlRule(session.baseUrl, session, rule, index: index);
      _successMessage = 'Rule saved successfully.';
      // Refresh the rules list after saving
      _rules = await repository.getParentalControlRules(session.baseUrl, session);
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

  Future<bool> deleteRule(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.deleteParentalControlRule(session.baseUrl, session, index);
      _successMessage = 'Rule deleted successfully.';
      _rules = await repository.getParentalControlRules(session.baseUrl, session);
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

  Future<bool> deleteAllRules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.deleteAllParentalControlRules(session.baseUrl, session);
      _successMessage = 'All rules deleted successfully.';
      _rules = await repository.getParentalControlRules(session.baseUrl, session);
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
