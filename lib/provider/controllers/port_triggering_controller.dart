import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/port_trigger_entry.dart';
import '../../data/repositories/dashboard_repository.dart';

class PortTriggeringController extends ChangeNotifier {
  AppState _state = AppState.idle;
  List<PortTriggerEntry> _rules = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  List<PortTriggerEntry> get rules => _rules;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchRules(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _rules = await repository.getPortTriggers(session.baseUrl, session);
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
    PortTriggerEntry entry, {
    int? index,
  }) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.savePortTrigger(session.baseUrl, session, entry, index: index);
      _successMessage = 'Port triggering rule saved successfully.';
      await fetchRules(repository, session); // Refresh rules list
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
      await repository.deletePortTrigger(session.baseUrl, session, index);
      _successMessage = 'Port triggering rule deleted.';
      await fetchRules(repository, session);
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
      await repository.deleteAllPortTriggers(session.baseUrl, session);
      _successMessage = 'All port triggering rules deleted.';
      await fetchRules(repository, session);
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
