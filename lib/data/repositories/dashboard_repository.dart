import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';

/// Repository that delegates all dashboard data operations to the provided
/// [RouterDriver].
///
/// This layer:
///   - Acts as the single source of truth for dashboard data.
///   - Catches [DriverException]s and re-throws them as [NetworkException]s
///     so that ViewModels only need to handle [NetworkException].
///   - Allows the UI layer to be completely decoupled from driver specifics.
class DashboardRepository {
  DashboardRepository(this.driver);

  /// The driver implementation selected during fingerprinting.
  final RouterDriver driver;

  // ---------------------------------------------------------------------------
  // Wi-Fi
  // ---------------------------------------------------------------------------

  /// Retrieves the current Wi-Fi configuration from the router.
  Future<WifiInfoModel> getWifiInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWifiInfo(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get Wi-Fi info: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Changes the Wi-Fi password to [newPassword].
  Future<void> changeWifiPassword(
    String baseUrl,
    SessionModel session,
    String newPassword,
  ) async {
    try {
      await driver.changeWifiPassword(baseUrl, session, newPassword);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to change Wi-Fi password: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Changes the Wi-Fi SSID (network name) to [newSsid].
  Future<void> changeWifiSsid(
    String baseUrl,
    SessionModel session,
    String newSsid,
  ) async {
    try {
      await driver.changeWifiSsid(baseUrl, session, newSsid);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to change SSID: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // WAN
  // ---------------------------------------------------------------------------

  /// Retrieves current WAN / internet connection details.
  Future<WanInfoModel> getWanInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWanInfo(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get WAN info: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Clients
  // ---------------------------------------------------------------------------

  /// Returns the list of devices currently connected to the router.
  Future<List<ConnectedDeviceModel>> getConnectedDevices(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getClients(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get connected devices: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Firmware
  // ---------------------------------------------------------------------------

  /// Retrieves the router's firmware version string.
  Future<String> getFirmwareVersion(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getFirmwareVersion(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get firmware version: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Reboot
  // ---------------------------------------------------------------------------

  /// Triggers a router reboot.
  Future<void> reboot(String baseUrl, SessionModel session) async {
    try {
      await driver.reboot(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to reboot: ${e.message}',
        code: e.code,
      );
    }
  }
}
