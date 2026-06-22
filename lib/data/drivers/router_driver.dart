import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';

/// Abstract contract that every router-specific driver must implement.
///
/// Drivers translate high-level operations (login, get info, change settings)
/// into the router's actual HTTP protocol — be it form posts, REST JSON, or
/// custom CGI scripts.
abstract class RouterDriver {
  /// Human-readable identifier for this driver (e.g. 'TPLinkAXDriver').
  String get driverName;

  /// `true` when the driver operates in limited mode and cannot guarantee
  /// complete data (e.g. [GenericDriver] using Basic auth guessing).
  bool get isLimitedMode;

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------

  /// Authenticates against the router at [baseUrl] using [username] and
  /// [password]. Returns an [AuthResultModel] describing the outcome.
  Future<AuthResultModel> login(
    String baseUrl,
    String username,
    String password,
  );

  // ---------------------------------------------------------------------------
  // Wi-Fi
  // ---------------------------------------------------------------------------

  /// Retrieves the current Wi-Fi configuration.
  Future<WifiInfoModel> getWifiInfo(String baseUrl, SessionModel session);

  /// Changes the Wi-Fi password to [newPassword].
  Future<void> changeWifiPassword(
    String baseUrl,
    SessionModel session,
    String newPassword,
  );

  /// Changes the Wi-Fi SSID (network name) to [newSsid].
  Future<void> changeWifiSsid(
    String baseUrl,
    SessionModel session,
    String newSsid,
  );

  // ---------------------------------------------------------------------------
  // Device management
  // ---------------------------------------------------------------------------

  /// Triggers a router reboot.
  Future<void> reboot(String baseUrl, SessionModel session);

  /// Returns a list of currently connected client devices.
  Future<List<ConnectedDeviceModel>> getClients(
    String baseUrl,
    SessionModel session,
  );

  // ---------------------------------------------------------------------------
  // Status & info
  // ---------------------------------------------------------------------------

  /// Returns current WAN / internet connection details.
  Future<WanInfoModel> getWanInfo(String baseUrl, SessionModel session);

  /// Returns the router's firmware version string.
  Future<String> getFirmwareVersion(String baseUrl, SessionModel session);
}
