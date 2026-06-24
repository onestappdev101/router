import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_state.dart';
import '../../data/drivers/driver_registry.dart';
import '../../data/models/fingerprint_result_model.dart';
import '../../data/models/wifi_info_model.dart';
import '../../data/models/wan_info_model.dart';
import '../../data/models/connected_device_model.dart';
import '../../data/models/session_model.dart';
import '../../data/models/router_info_model.dart';
import '../../data/repositories/dashboard_repository.dart';

/// ViewModel for Phase 7 — Unified Router Dashboard.
/// Holds all data fetched by the active RouterDriver via DashboardRepository.
class DashboardController extends ChangeNotifier {
  AppState _wifiState = AppState.idle;
  AppState _wanState = AppState.idle;
  AppState _devicesState = AppState.idle;
  AppState _adminState = AppState.idle;

  WifiInfoModel? _wifiInfo;
  WanInfoModel? _wanInfo;
  List<ConnectedDeviceModel> _connectedDevices = [];
  String? _firmwareVersion;
  RouterInfoModel? _routerInfo;
  SessionModel? _session;
  DashboardRepository? _repository;

  bool _isWifiPasswordVisible = false;
  bool _isRebooting = false;
  String? _error;
  int _currentTabIndex = 0;

  // Getters
  AppState get wifiState => _wifiState;
  AppState get wanState => _wanState;
  AppState get devicesState => _devicesState;
  AppState get adminState => _adminState;
  WifiInfoModel? get wifiInfo => _wifiInfo;
  WanInfoModel? get wanInfo => _wanInfo;
  List<ConnectedDeviceModel> get connectedDevices => _connectedDevices;
  String? get firmwareVersion => _firmwareVersion;
  RouterInfoModel? get routerInfo => _routerInfo;
  SessionModel? get session => _session;
  DashboardRepository? get repository => _repository;
  bool get isWifiPasswordVisible => _isWifiPasswordVisible;
  bool get isRebooting => _isRebooting;
  String? get error => _error;
  int get currentTabIndex => _currentTabIndex;

  bool get isConnected =>
      _session != null && (_wifiInfo != null || _wanInfo != null);

  /// Called once after successful auth (Phase 6) to set the active session & router info.
  void setActiveSession(SessionModel session, RouterInfoModel routerInfo) {
    _session = session;
    _routerInfo = routerInfo;

    final fp = FingerprintResultModel(
      brand: routerInfo.brand ?? 'unknown',
      model: routerInfo.model,
      firmware: routerInfo.firmware,
      confidence: routerInfo.confidence ?? 'none',
      isAxSeries: routerInfo.driverName == AppConstants.driverTPLinkAX,
    );

    final driver = DriverRegistry.select(fp);
    _repository = DashboardRepository(driver);

    notifyListeners();
    _loadAllData();
  }

  void _loadAllData() {
    _loadWifiInfo();
    _loadWanInfo();
    _loadDevices();
    _loadFirmware();
  }

  void _loadWifiInfo() {
    if (_repository == null || _session == null) return;
    _wifiState = AppState.loading;
    notifyListeners();

    _repository!.getWifiInfo(_session!.baseUrl, _session!).then((info) {
      _wifiInfo = info;
      _wifiState = AppState.success;
      notifyListeners();
    }).catchError((e) {
      _error = e.toString();
      _wifiState = AppState.error;
      notifyListeners();
    });
  }

  void _loadWanInfo() {
    if (_repository == null || _session == null) return;
    _wanState = AppState.loading;
    notifyListeners();

    _repository!.getWanInfo(_session!.baseUrl, _session!).then((info) {
      _wanInfo = info;
      _wanState = AppState.success;
      notifyListeners();
    }).catchError((e) {
      _error = e.toString();
      _wanState = AppState.error;
      notifyListeners();
    });
  }

  void _loadDevices() {
    if (_repository == null || _session == null) return;
    _devicesState = AppState.loading;
    notifyListeners();

    _repository!.getConnectedDevices(_session!.baseUrl, _session!).then((devices) {
      _connectedDevices = devices;
      _devicesState = _connectedDevices.isEmpty ? AppState.empty : AppState.success;
      notifyListeners();
    }).catchError((e) {
      _error = e.toString();
      _devicesState = AppState.error;
      notifyListeners();
    });
  }

  void _loadFirmware() {
    if (_repository == null || _session == null) return;
    _adminState = AppState.loading;
    notifyListeners();

    _repository!.getFirmwareVersion(_session!.baseUrl, _session!).then((ver) {
      _firmwareVersion = ver;
      _adminState = AppState.success;
      notifyListeners();
    }).catchError((e) {
      _error = e.toString();
      _adminState = AppState.error;
      notifyListeners();
    });
  }

  void toggleWifiPasswordVisibility() {
    _isWifiPasswordVisible = !_isWifiPasswordVisible;
    notifyListeners();
  }

  Future<void> reboot() async {
    if (_repository == null || _session == null) return;
    _isRebooting = true;
    notifyListeners();
    try {
      await _repository!.reboot(_session!.baseUrl, _session!);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isRebooting = false;
      notifyListeners();
    }
  }

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void refreshAll() {
    _loadAllData();
  }

  void logout() {
    _session = null;
    _routerInfo = null;
    _repository = null;
    _wifiInfo = null;
    _wanInfo = null;
    _connectedDevices = [];
    _firmwareVersion = null;
    _currentTabIndex = 0;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
