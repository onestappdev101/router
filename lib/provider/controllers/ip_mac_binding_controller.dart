import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_state.dart';
import 'package:onest_router_solution/data/models/arp_entry.dart';
import 'package:onest_router_solution/data/models/binding_entry.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/repositories/dashboard_repository.dart';

class IpMacBindingController extends ChangeNotifier {
  AppState _arpState = AppState.idle;
  AppState _bindingState = AppState.idle;
  List<ArpEntry> _arpList = [];
  List<BindingEntry> _bindingEntries = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;
  int _currentTabIndex = 0;

  AppState get arpState => _arpState;
  AppState get bindingState => _bindingState;
  List<ArpEntry> get arpList => _arpList;
  List<BindingEntry> get bindingEntries => _bindingEntries;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;
  int get currentTabIndex => _currentTabIndex;

  set currentTabIndex(int value) {
    _currentTabIndex = value;
    notifyListeners();
  }

  Future<void> fetchArpList(DashboardRepository repository, SessionModel session) async {
    _arpState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _arpList = await repository.getArpList(session.baseUrl, session);
      _arpState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _arpState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchBindingEntries(DashboardRepository repository, SessionModel session) async {
    _bindingState = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _bindingEntries = await repository.getBindingEntries(session.baseUrl, session);
      _bindingState = AppState.success;
    } catch (e) {
      _error = e.toString();
      _bindingState = AppState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> bindArp(DashboardRepository repository, SessionModel session, String ip, String mac) async {
    return _save(
      () => repository.bindArpEntry(session.baseUrl, session, ip, mac),
      'ARP entry bound.',
      () => fetchArpList(repository, session),
    );
  }

  Future<bool> unbindArp(DashboardRepository repository, SessionModel session, String ip, String mac) async {
    return _save(
      () => repository.unbindArpEntry(session.baseUrl, session, ip, mac),
      'ARP entry unbound.',
      () => fetchArpList(repository, session),
    );
  }

  Future<bool> saveBindingEntry(
    DashboardRepository repository,
    SessionModel session,
    BindingEntry entry, {
    int? index,
  }) async {
    return _save(
      () => repository.saveBindingEntry(session.baseUrl, session, entry, index: index),
      'Binding entry saved.',
      () => fetchBindingEntries(repository, session),
    );
  }

  Future<bool> deleteBindingEntry(
    DashboardRepository repository,
    SessionModel session,
    int id,
  ) async {
    return _save(
      () => repository.deleteBindingEntry(session.baseUrl, session, id),
      'Binding entry deleted.',
      () => fetchBindingEntries(repository, session),
    );
  }

  Future<bool> deleteAllBindingEntries(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.deleteAllBindingEntries(session.baseUrl, session),
      'All binding entries deleted.',
      () => fetchBindingEntries(repository, session),
    );
  }

  Future<bool> enableAllBindingEntries(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.enableAllBindingEntries(session.baseUrl, session),
      'All binding entries enabled.',
      () => fetchBindingEntries(repository, session),
    );
  }

  Future<bool> disableAllBindingEntries(
    DashboardRepository repository,
    SessionModel session,
  ) async {
    return _save(
      () => repository.disableAllBindingEntries(session.baseUrl, session),
      'All binding entries disabled.',
      () => fetchBindingEntries(repository, session),
    );
  }

  Future<bool> toggleBindingEntry(
    DashboardRepository repository,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    return _save(
      () => repository.enableBindingEntry(session.baseUrl, session, id: id, enabled: enabled),
      enabled ? 'Binding entry enabled.' : 'Binding entry disabled.',
      () => fetchBindingEntries(repository, session),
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
