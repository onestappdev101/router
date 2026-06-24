import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/ac_schedule_entry.dart';
import '../../data/models/ac_target_entry.dart';
import '../../data/models/ac_host_entry.dart';
import '../../data/models/ac_rule_entry.dart';
import '../../data/repositories/dashboard_repository.dart';

class AccessControlController extends ChangeNotifier {
  AppState _state = AppState.idle;
  AppState _targetState = AppState.idle;
  AppState _hostState = AppState.idle;
  AppState _ruleState = AppState.idle;

  List<AcScheduleEntry> _schedules = [];
  List<AcTargetEntry> _targets = [];
  List<AcHostEntry> _hosts = [];
  List<AcRuleEntry> _rules = [];

  String? _error;
  bool _isSaving = false;
  String? _successMessage;
  int _currentTabIndex = 0;

  AppState get state => _state;
  AppState get targetState => _targetState;
  AppState get hostState => _hostState;
  AppState get ruleState => _ruleState;
  List<AcScheduleEntry> get schedules => _schedules;
  List<AcTargetEntry> get targets => _targets;
  List<AcHostEntry> get hosts => _hosts;
  List<AcRuleEntry> get rules => _rules;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Schedules
  // ---------------------------------------------------------------------------

  Future<void> fetchSchedules(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _schedules = await repository.getAccessControlSchedules(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveSchedule(
    DashboardRepository repository,
    SessionModel session,
    AcScheduleEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveAccessControlSchedule(session.baseUrl, session, entry, index: index),
      'Schedule saved successfully.',
      () => fetchSchedules(repository, session),
    );
  }

  Future<bool> deleteSchedule(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    return _save(
      () => repository.deleteAccessControlSchedule(session.baseUrl, session, index),
      'Schedule deleted.',
      () => fetchSchedules(repository, session),
    );
  }

  Future<bool> deleteAllSchedules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllAccessControlSchedules(session.baseUrl, session),
      'All schedules deleted.',
      () => fetchSchedules(repository, session),
    );
  }

  // ---------------------------------------------------------------------------
  // Targets
  // ---------------------------------------------------------------------------

  Future<void> fetchTargets(DashboardRepository repository, SessionModel session) async {
    _targetState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _targets = await repository.getAccessControlTargets(session.baseUrl, session);
      _targetState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _targetState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveTarget(
    DashboardRepository repository,
    SessionModel session,
    AcTargetEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveAccessControlTarget(session.baseUrl, session, entry, index: index),
      'Target saved successfully.',
      () => fetchTargets(repository, session),
    );
  }

  Future<bool> deleteTarget(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    return _save(
      () => repository.deleteAccessControlTarget(session.baseUrl, session, index),
      'Target deleted.',
      () => fetchTargets(repository, session),
    );
  }

  Future<bool> deleteAllTargets(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllAccessControlTargets(session.baseUrl, session),
      'All targets deleted.',
      () => fetchTargets(repository, session),
    );
  }

  // ---------------------------------------------------------------------------
  // Hosts
  // ---------------------------------------------------------------------------

  Future<void> fetchHosts(DashboardRepository repository, SessionModel session) async {
    _hostState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _hosts = await repository.getAccessControlHosts(session.baseUrl, session);
      _hostState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _hostState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveHost(
    DashboardRepository repository,
    SessionModel session,
    AcHostEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveAccessControlHost(session.baseUrl, session, entry, index: index),
      'Host saved successfully.',
      () => fetchHosts(repository, session),
    );
  }

  Future<bool> deleteHost(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    return _save(
      () => repository.deleteAccessControlHost(session.baseUrl, session, index),
      'Host deleted.',
      () => fetchHosts(repository, session),
    );
  }

  Future<bool> deleteAllHosts(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllAccessControlHosts(session.baseUrl, session),
      'All hosts deleted.',
      () => fetchHosts(repository, session),
    );
  }

  // ---------------------------------------------------------------------------
  // Rules
  // ---------------------------------------------------------------------------

  Future<void> fetchRules(DashboardRepository repository, SessionModel session) async {
    _ruleState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _rules = await repository.getAccessControlRules(session.baseUrl, session);
      _ruleState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _ruleState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveRule(
    DashboardRepository repository,
    SessionModel session,
    AcRuleEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveAccessControlRule(session.baseUrl, session, entry, index: index),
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
      () => repository.deleteAccessControlRule(session.baseUrl, session, index),
      'Rule deleted.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> deleteAllRules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllAccessControlRules(session.baseUrl, session),
      'All rules deleted.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> enableAllRules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.enableAllAccessControlRules(session.baseUrl, session),
      'All rules enabled.',
      () => fetchRules(repository, session),
    );
  }

  Future<bool> disableAllRules(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.disableAllAccessControlRules(session.baseUrl, session),
      'All rules disabled.',
      () => fetchRules(repository, session),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared save helper
  // ---------------------------------------------------------------------------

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
}
