import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_state.dart';
import 'package:onest_router_solution/data/models/backup_restore_model.dart';
import 'package:onest_router_solution/data/models/password_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/software_upgrade_model.dart';
import 'package:onest_router_solution/data/models/time_model.dart';
import 'package:onest_router_solution/data/repositories/dashboard_repository.dart';

class SettingsController extends ChangeNotifier {
  AppState _state = AppState.idle;
  String? _error;
  String? _successMessage;
  final bool _isLoading = false;
  bool _isSaving = false;

  AppState get state => _state;
  String? get error => _error;
  String? get successMessage => _successMessage;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  // Time
  TimeModel? _timeConfig;
  TimeModel? get timeConfig => _timeConfig;

  Future<void> fetchTime(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _timeConfig = await repository.getSystemTime(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveTime(DashboardRepository repository, SessionModel session, TimeModel config) async {
    return _save(
      () => repository.setSystemTime(session.baseUrl, session, config),
      'System time saved.',
      () => fetchTime(repository, session),
    );
  }

  // Diagnostics

  String? _diagnostics;
  String? get diagnostics => _diagnostics;

  Future<void> fetchDiagnostics(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _diagnostics = await repository.getDiagnostics(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  // Ping

  String? _pingResult;
  String? get pingResult => _pingResult;

  Future<void> ping(DashboardRepository repository, SessionModel session, String address) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _pingResult = await repository.ping(session.baseUrl, session, address);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  // Traceroute

  String? _tracerouteResult;
  String? get tracerouteResult => _tracerouteResult;

  Future<void> traceroute(DashboardRepository repository, SessionModel session, String address) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _tracerouteResult = await repository.traceroute(session.baseUrl, session, address);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  // Factory Reset

  Future<bool> factoryReset(DashboardRepository repository, SessionModel session) async {
    return _save(
      () => repository.factoryReset(session.baseUrl, session),
      'Router will reset to factory defaults.',
      () async {},
    );
  }

  // Firmware Upgrade Info

  String? _firmwareInfo;
  String? get firmwareInfo => _firmwareInfo;

  Future<void> fetchFirmwareInfo(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _firmwareInfo = await repository.getFirmwareUpgradeInfo(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> upgradeFirmware(DashboardRepository repository, SessionModel session, SoftwareUpgradeModel config) async {
    return _save(
      () => repository.upgradeFirmware(session.baseUrl, session, config),
      'Firmware upgrade started.',
      () => fetchFirmwareInfo(repository, session),
    );
  }

  // Backup & Restore

  Future<bool> backupConfig(DashboardRepository repository, SessionModel session) async {
    return _save(
      () => repository.backupConfig(session.baseUrl, session),
      'Config backup completed.',
      () async {},
    );
  }

  Future<bool> restoreConfig(DashboardRepository repository, SessionModel session, BackupRestoreModel config) async {
    return _save(
      () => repository.restoreConfig(session.baseUrl, session, config),
      'Config restore completed.',
      () async {},
    );
  }

  // Password

  Future<bool> changePassword(DashboardRepository repository, SessionModel session, PasswordModel config) async {
    return _save(
      () => repository.changeLoginPassword(session.baseUrl, session, config),
      'Login password changed.',
      () async {},
    );
  }

  // System Logs

  String? _systemLogs;
  String? get systemLogs => _systemLogs;

  Future<void> fetchSystemLogs(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _systemLogs = await repository.getSystemLogs(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  // Statistics

  String? _statistics;
  String? get statistics => _statistics;

  Future<void> fetchStatistics(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _statistics = await repository.getSystemStatistics(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  // Shared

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
