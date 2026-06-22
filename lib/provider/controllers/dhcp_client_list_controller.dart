import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/dhcp_client_entry.dart';
import '../../data/repositories/dashboard_repository.dart';

class DhcpClientListController extends ChangeNotifier {
  AppState _state = AppState.idle;
  List<DhcpClientEntry> _clients = [];
  String? _error;

  AppState get state => _state;
  List<DhcpClientEntry> get clients => _clients;
  String? get error => _error;

  Future<void> fetchClients(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _clients = await repository.getDhcpClientList(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
      _clients = [];
    } finally {
      notifyListeners();
    }
  }
}
