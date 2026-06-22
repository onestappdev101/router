import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/setup_repository.dart';
import '../../data/models/discovery_result_model.dart';
import '../../data/models/fingerprint_result_model.dart';
import '../../data/models/router_info_model.dart';
import '../../data/models/session_model.dart';

/// Setup pipeline stages matching the 6 steps shown to the user.
enum SetupStage { brand, firmware, discovery, fingerprint, driver, login }

/// Type of firmware installed on the router.
enum FirmwareType { stock, custom }

/// ViewModel for the full 6-phase setup pipeline (Phases 1–6 of architecture).
class SetupController extends ChangeNotifier {
  final SetupRepository _repository;

  SetupController(this._repository) {
    _stages = _repository.getStages();
    _brands = _repository.getBrands();
    _firmwareOptions = _repository.getFirmwareOptions();
    _customFirmwareList = _repository.getCustomFirmwareList();
  }

  // --- Stage navigation ---
  SetupStage _currentStage = SetupStage.brand;
  List<dynamic> _stages = [];
  List<dynamic> _brands = [];
  List<dynamic> _firmwareOptions = [];
  List<dynamic> _customFirmwareList = [];

  // --- Brand selection ---
  String? _selectedBrand;

  // --- Firmware selection ---
  int? _selectedFirmwareIndex;
  String? _selectedCustomFirmware;
  String _firmwareSearchQuery = '';

  // --- Discovery (Phase 1 + 2) ---
  AppState _discoveryState = AppState.idle;
  DiscoveryResultModel? _discoveryResult;
  String _discoveryStatus = '';
  double _discoveryProgress = 0.0;

  // --- Fingerprint (Phase 3) ---
  AppState _fingerprintState = AppState.idle;
  FingerprintResultModel? _fingerprintResult;

  // --- Driver (Phase 4) ---
  RouterInfoModel? _routerInfo;
  String? _selectedDriverName;

  // --- Auth (Phase 5–6) ---
  AppState _authState = AppState.idle;
  final TextEditingController usernameController = TextEditingController(text: 'admin');
  final TextEditingController passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  int _authAttemptsRemaining = AppConstants.maxAuthAttempts;
  String? _authError;
  String? _detectedAuthMethod;
  SessionModel? _activeSession;

  // --- General ---
  String? _errorCode;
  String? _errorMessage;

  // Getters — Stage
  SetupStage get currentStage => _currentStage;
  int get currentStepIndex => SetupStage.values.indexOf(_currentStage);
  int get totalSteps => SetupStage.values.length;
  List<dynamic> get stages => _stages;
  List<dynamic> get brands => _brands;
  List<dynamic> get firmwareOptions => _firmwareOptions;
  List<dynamic> get customFirmwareList => _customFirmwareList;

  // Getters — Brand
  String? get selectedBrand => _selectedBrand;

  // Getters — Firmware
  int? get selectedFirmwareIndex => _selectedFirmwareIndex;
  String? get selectedCustomFirmware => _selectedCustomFirmware;
  String get firmwareSearchQuery => _firmwareSearchQuery;

  List<dynamic> get filteredCustomFirmware {
    if (_firmwareSearchQuery.isEmpty) return _customFirmwareList;
    final q = _firmwareSearchQuery.toLowerCase();
    return _customFirmwareList
        .where((f) => f.toString().toLowerCase().contains(q))
        .toList();
  }

  // Getters — Discovery
  AppState get discoveryState => _discoveryState;
  DiscoveryResultModel? get discoveryResult => _discoveryResult;
  String get discoveryStatus => _discoveryStatus;
  double get discoveryProgress => _discoveryProgress;

  // Getters — Fingerprint
  AppState get fingerprintState => _fingerprintState;
  FingerprintResultModel? get fingerprintResult => _fingerprintResult;

  // Getters — Driver
  RouterInfoModel? get routerInfo => _routerInfo;
  String? get selectedDriverName => _selectedDriverName;

  // Getters — Auth
  AppState get authState => _authState;
  bool get isPasswordVisible => _isPasswordVisible;
  int get authAttemptsRemaining => _authAttemptsRemaining;
  String? get authError => _authError;
  String? get detectedAuthMethod => _detectedAuthMethod;
  SessionModel? get activeSession => _activeSession;

  // Getters — Error
  String? get errorCode => _errorCode;
  String? get errorMessage => _errorMessage;

  bool get canProceedFromBrand => _selectedBrand != null;
  bool get canProceedFromFirmware => _selectedFirmwareIndex != null;
  bool get isSetupComplete => _activeSession != null;

  // UI Compatibility Getters
  int get currentStep => currentStepIndex;
  bool get discoveryComplete => _discoveryState == AppState.success;
  String get routerName => _routerInfo?.brand ?? _selectedBrand ?? 'Router';
  bool get connected => _activeSession != null;
  bool get isConnecting => _authState == AppState.loading;
  bool get obscurePassword => !_isPasswordVisible;

  String get username => usernameController.text;
  String get password => passwordController.text;

  void setUsername(String value) {
    usernameController.text = value;
    notifyListeners();
  }

  void setPassword(String value) {
    passwordController.text = value;
    notifyListeners();
  }

  void onTextChanged() {
    notifyListeners();
  }

  Future<void> connect() async {
    await login();
  }

  FirmwareType? get selectedFirmware {
    if (_selectedFirmwareIndex == null) return null;
    return _selectedFirmwareIndex == 0 ? FirmwareType.stock : FirmwareType.custom;
  }

  // ───────────────────────────── Brand ─────────────────────────────
  void selectBrand(String brand) {
    _selectedBrand = brand;
    notifyListeners();
  }

  void goToFirmware() {
    if (!canProceedFromBrand) return;
    _currentStage = SetupStage.firmware;
    notifyListeners();
  }

  // ───────────────────────────── Firmware ──────────────────────────
  void selectFirmware(FirmwareType type) {
    _selectedFirmwareIndex = type == FirmwareType.stock ? 0 : 1;
    _selectedCustomFirmware = null;
    notifyListeners();
  }

  void previousStep() {
    goBack();
  }

  void nextStep() {
    switch (_currentStage) {
      case SetupStage.brand:
        goToFirmware();
        break;
      case SetupStage.firmware:
        goToDiscovery();
        break;
      case SetupStage.discovery:
        _goToFingerprint();
        break;
      case SetupStage.fingerprint:
        _goToDriver();
        break;
      case SetupStage.driver:
        goToLogin();
        break;
      case SetupStage.login:
        login();
        break;
    }
  }

  void selectCustomFirmware(String firmware) {
    _selectedCustomFirmware = firmware;
    notifyListeners();
  }

  void setFirmwareSearchQuery(String query) {
    _firmwareSearchQuery = query;
    notifyListeners();
  }

  void goToDiscovery() {
    if (!canProceedFromFirmware) return;
    _currentStage = SetupStage.discovery;
    notifyListeners();
    _runDiscovery();
  }

  // ───────────────────────── Discovery (Phase 1+2) ─────────────────
  Future<void> _runDiscovery() async {
    _discoveryState = AppState.loading;
    _discoveryProgress = 0.0;
    _discoveryStatus = 'Checking default gateway...';
    notifyListeners();

    try {
      // Step 1: progress 20%
      await Future.delayed(const Duration(milliseconds: 600));
      _discoveryProgress = 0.2;
      _discoveryStatus = 'Checking default gateway...';
      notifyListeners();

      // Step 2: Run discovery
      _discoveryResult = await _repository.discoverRouter();

      if (_discoveryResult!.success) {
        _discoveryProgress = 0.6;
        _discoveryStatus =
            _discoveryResult!.method == 'subnet_scan'
                ? 'Router found via subnet scan at ${_discoveryResult!.gateway}'
                : 'Gateway detected at ${_discoveryResult!.gateway}';
        notifyListeners();

        // Step 3: Verify reachability
        await Future.delayed(const Duration(milliseconds: 500));
        _discoveryProgress = 1.0;
        _discoveryStatus = 'Router reachable! ✓';
        _discoveryState = AppState.success;
        notifyListeners();

        // Auto-advance to fingerprint after brief pause
        await Future.delayed(const Duration(milliseconds: 800));
        _goToFingerprint();
      } else {
        _discoveryState = AppState.error;
        _errorCode = _discoveryResult!.error ?? AppConstants.errNoRouterFound;
        _errorMessage = _discoveryResult!.error;
        notifyListeners();
      }
    } catch (e) {
      _discoveryState = AppState.error;
      _errorCode = AppConstants.errConnectionTimeout;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> retryDiscovery() async {
    _discoveryState = AppState.idle;
    _errorCode = null;
    _errorMessage = null;
    notifyListeners();
    await _runDiscovery();
  }

  void resetSetup() {
    _currentStage = SetupStage.brand;
    _selectedBrand = null;
    _selectedFirmwareIndex = null;
    _selectedCustomFirmware = null;
    _discoveryState = AppState.idle;
    _discoveryResult = null;
    _discoveryStatus = '';
    _discoveryProgress = 0.0;
    _fingerprintState = AppState.idle;
    _fingerprintResult = null;
    _routerInfo = null;
    _selectedDriverName = null;
    _authState = AppState.idle;
    _authAttemptsRemaining = AppConstants.maxAuthAttempts;
    _authError = null;
    _detectedAuthMethod = null;
    _activeSession = null;
    _errorCode = null;
    _errorMessage = null;
    usernameController.text = 'admin';
    passwordController.clear();
    notifyListeners();
  }

  // ───────────────────────── Fingerprint (Phase 3) ─────────────────
  void _goToFingerprint() {
    _currentStage = SetupStage.fingerprint;
    _fingerprintState = AppState.loading;
    notifyListeners();
    _runFingerprint();
  }

  Future<void> _runFingerprint() async {
    try {
      final baseUrl = _discoveryResult?.gateway != null
          ? 'http://${_discoveryResult!.gateway}'
          : 'http://192.168.1.1';

      _fingerprintResult = await _repository.fingerprintRouter(baseUrl);
      _fingerprintState = AppState.success;
      notifyListeners();

      // Auto-advance to driver selection after brief pause
      await Future.delayed(const Duration(milliseconds: 1000));
      _goToDriver();
    } catch (e) {
      // Fingerprinting failed → use selected brand as fallback
      _fingerprintResult = FingerprintResultModel(
        brand: _selectedBrand?.toLowerCase() ?? 'unknown',
        model: null,
        firmware: _selectedFirmwareIndex == 1 ? 'custom' : 'stock',
        confidence: AppConstants.confidenceLow,
      );
      _fingerprintState = AppState.success;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 800));
      _goToDriver();
    }
  }

  // ───────────────────────── Driver (Phase 4) ──────────────────────
  void _goToDriver() {
    _currentStage = SetupStage.driver;

    // Select driver based on fingerprint
    final fp = _fingerprintResult;
    if (fp == null || fp.confidence == AppConstants.confidenceNone) {
      _selectedDriverName = AppConstants.driverGeneric;
    } else {
      _selectedDriverName = _mapBrandToDriver(fp);
    }

    _routerInfo = RouterInfoModel(
      ip: _discoveryResult?.gateway ?? '192.168.1.1',
      brand: _fingerprintResult?.brand,
      model: _fingerprintResult?.model,
      firmware: _fingerprintResult?.firmware,
      confidence: _fingerprintResult?.confidence,
      discoveryMethod: _discoveryResult?.method,
      driverName: _selectedDriverName,
      isLimitedMode: _selectedDriverName == AppConstants.driverGeneric,
    );

    notifyListeners();
  }

  String _mapBrandToDriver(FingerprintResultModel fp) {
    switch (fp.brand.toLowerCase()) {
      case 'tp-link':
      case 'tplink':
        return fp.isAxSeries
            ? AppConstants.driverTPLinkAX
            : AppConstants.driverTPLinkOld;
      case 'asus':
        return AppConstants.driverAsus;
      case 'huawei':
        return AppConstants.driverHuawei;
      case 'openwrt':
        return AppConstants.driverOpenWrt;
      default:
        return AppConstants.driverGeneric;
    }
  }

  void goToLogin() {
    _currentStage = SetupStage.login;
    // Auto-detect auth method based on driver
    _detectedAuthMethod = _detectAuthMethod(_selectedDriverName);
    notifyListeners();
  }

  String _detectAuthMethod(String? driverName) {
    switch (driverName) {
      case AppConstants.driverTPLinkAX:
        return AppConstants.authCookie;
      case AppConstants.driverHuawei:
        return AppConstants.authBearer;
      case AppConstants.driverAsus:
        return AppConstants.authCookie;
      case AppConstants.driverOpenWrt:
        return AppConstants.authCookie;
      default:
        return AppConstants.authBasic;
    }
  }

  // ───────────────────────── Auth (Phase 5+6) ──────────────────────
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  Future<void> login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) return;

    _authState = AppState.loading;
    _authError = null;
    notifyListeners();

    try {
      final result = await _repository.connectToRouter(
        usernameController.text.trim(),
        passwordController.text,
        baseUrl: _routerInfo != null ? 'http://${_routerInfo!.ip}' : 'http://192.168.1.1',
        driverName: _selectedDriverName ?? AppConstants.driverGeneric,
      );

      if (result.authenticated) {
        _activeSession = SessionModel(
          routerIp: _routerInfo?.ip ?? '192.168.1.1',
          baseUrl: _routerInfo != null ? 'http://${_routerInfo!.ip}' : 'http://192.168.1.1',
          username: usernameController.text.trim(),
          token: result.token,
          sessionCookie: result.sessionCookie,
          authMethod: result.method,
          createdAt: DateTime.now(),
          isLimitedMode: _selectedDriverName == AppConstants.driverGeneric,
        );
        _authState = AppState.success;
        notifyListeners();
      } else {
        _authAttemptsRemaining--;
        _authError = result.error ?? AppConstants.errAuthFailed;
        _authState = AppState.error;
        notifyListeners();
      }
    } catch (e) {
      _authAttemptsRemaining--;
      _authError = e.toString();
      _authState = AppState.error;
      notifyListeners();
    }
  }

  void goBack() {
    switch (_currentStage) {
      case SetupStage.brand:
        break;
      case SetupStage.firmware:
        _currentStage = SetupStage.brand;
      case SetupStage.discovery:
        _currentStage = SetupStage.firmware;
      case SetupStage.fingerprint:
        _currentStage = SetupStage.discovery;
      case SetupStage.driver:
        _currentStage = SetupStage.fingerprint;
      case SetupStage.login:
        _currentStage = SetupStage.driver;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
