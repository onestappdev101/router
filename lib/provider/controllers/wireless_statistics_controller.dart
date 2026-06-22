import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/wireless_station_entry.dart';
import '../../data/repositories/dashboard_repository.dart';

class WirelessStatisticsController extends ChangeNotifier {
  AppState _state = AppState.idle;
  List<WirelessStationEntry> _stations = [];
  String? _error;

  AppState get state => _state;
  List<WirelessStationEntry> get stations => _stations;
  String? get error => _error;

  Future<void> fetchStations(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();

    try {
      _stations = await repository.getWirelessStationList(session.baseUrl, session);
      _state = _stations.isEmpty ? AppState.empty : AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
    } finally {
      notifyListeners();
    }
  }
}
