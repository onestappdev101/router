import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../data/models/session_model.dart';
import '../../data/models/dhcp_reservation_entry.dart';
import '../../data/repositories/dashboard_repository.dart';

class DhcpReservationController extends ChangeNotifier {
  AppState _state = AppState.idle;
  List<DhcpReservationEntry> _reservations = [];
  String? _error;
  bool _isSaving = false;
  String? _successMessage;

  AppState get state => _state;
  List<DhcpReservationEntry> get reservations => _reservations;
  String? get error => _error;
  bool get isSaving => _isSaving;
  String? get successMessage => _successMessage;

  Future<void> fetchReservations(DashboardRepository repository, SessionModel session) async {
    _state = AppState.loading;
    _error = null;
    notifyListeners();
    try {
      _reservations = await repository.getDhcpReservations(session.baseUrl, session);
      _state = AppState.success;
    } catch (e) {
      _error = e.toString();
      _state = AppState.error;
      _reservations = [];
    } finally {
      notifyListeners();
    }
  }

  Future<bool> addReservation(
    DashboardRepository repository,
    SessionModel session,
    DhcpReservationEntry entry,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.addDhcpReservation(session.baseUrl, session, entry);
      _reservations = [..._reservations, entry];
      _successMessage = 'Reservation added successfully.';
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

  Future<bool> deleteReservation(
    DashboardRepository repository,
    SessionModel session,
    String macAddress,
  ) async {
    _isSaving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await repository.deleteDhcpReservation(session.baseUrl, session, macAddress);
      _reservations = _reservations.where((r) => r.macAddress != macAddress).toList();
      _successMessage = 'Reservation deleted.';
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
