import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_state.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/static_route_entry.dart';
import 'package:onest_router_solution/data/models/system_route_entry.dart';
import 'package:onest_router_solution/data/repositories/dashboard_repository.dart';

class AdvancedRoutingController extends ChangeNotifier {
  AppState _state = AppState.idle;
  AppState _sysState = AppState.idle;
  List<StaticRouteEntry> _staticRoutes = [];
  List<SystemRouteEntry> _systemRoutes = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;
  int _currentTabIndex = 0;

  AppState get state => _state;
  AppState get sysState => _sysState;
  List<StaticRouteEntry> get staticRoutes => _staticRoutes;
  List<SystemRouteEntry> get systemRoutes => _systemRoutes;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;
  int get currentTabIndex => _currentTabIndex;

  set currentTabIndex(int value) {
    _currentTabIndex = value;
    notifyListeners();
  }

  Future<void> fetchStaticRoutes(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _staticRoutes = await repository.getStaticRoutes(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchSystemRoutes(DashboardRepository repository, SessionModel session) async {
    _sysState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _systemRoutes = await repository.getSystemRoutes(session.baseUrl, session);
      _sysState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _sysState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> saveStaticRoute(
    DashboardRepository repository,
    SessionModel session,
    StaticRouteEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveStaticRoute(session.baseUrl, session, entry, index: index),
      'Static route saved successfully.',
      () => fetchStaticRoutes(repository, session),
    );
  }

  Future<bool> deleteStaticRoute(
    DashboardRepository repository,
    SessionModel session,
    int index,
  ) async {
    return _save(
      () => repository.deleteStaticRoute(session.baseUrl, session, index),
      'Static route deleted successfully.',
      () => fetchStaticRoutes(repository, session),
    );
  }

  Future<bool> deleteAllStaticRoutes(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllStaticRoutes(session.baseUrl, session),
      'All static routes deleted.',
      () => fetchStaticRoutes(repository, session),
    );
  }

  Future<bool> enableAllStaticRoutes(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.enableAllStaticRoutes(session.baseUrl, session),
      'All static routes enabled.',
      () => fetchStaticRoutes(repository, session),
    );
  }

  Future<bool> disableAllStaticRoutes(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.disableAllStaticRoutes(session.baseUrl, session),
      'All static routes disabled.',
      () => fetchStaticRoutes(repository, session),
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
