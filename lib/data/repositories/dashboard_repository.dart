import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/models/wan_config_model.dart';
import 'package:onest_router_solution/data/models/lan_config_model.dart';
import 'package:onest_router_solution/data/models/mac_clone_model.dart';
import 'package:onest_router_solution/data/models/wireless_settings_model.dart';
import 'package:onest_router_solution/data/models/wireless_security_model.dart';
import 'package:onest_router_solution/data/models/wireless_mac_filter_model.dart';
import 'package:onest_router_solution/data/models/wireless_advanced_model.dart';
import 'package:onest_router_solution/data/models/wireless_station_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_settings_model.dart';
import 'package:onest_router_solution/data/models/dhcp_client_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_reservation_entry.dart';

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
  // Network Configs (WAN, LAN, MAC Clone)
  // ---------------------------------------------------------------------------

  /// Retrieves the WAN configuration.
  Future<WanConfigModel> getWanConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWanConfig(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get WAN config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the WAN configuration.
  Future<void> saveWanConfig(
    String baseUrl,
    SessionModel session,
    WanConfigModel config,
  ) async {
    try {
      await driver.saveWanConfig(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save WAN config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the LAN configuration.
  Future<LanConfigModel> getLanConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getLanConfig(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get LAN config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the LAN configuration.
  Future<void> saveLanConfig(
    String baseUrl,
    SessionModel session,
    LanConfigModel config,
  ) async {
    try {
      await driver.saveLanConfig(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save LAN config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the MAC Clone settings.
  Future<MacCloneModel> getMacClone(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getMacClone(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get MAC Clone: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the MAC Clone WAN MAC address.
  Future<void> saveMacClone(
    String baseUrl,
    SessionModel session,
    String wanMac,
  ) async {
    try {
      await driver.saveMacClone(baseUrl, session, wanMac);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save MAC Clone: ${e.message}',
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

  // ---------------------------------------------------------------------------
  // Wireless Configs (Settings, Security, MAC Filtering, Advanced, Statistics)
  // ---------------------------------------------------------------------------

  /// Retrieves the wireless settings.
  Future<WirelessSettingsModel> getWirelessSettings(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWirelessSettings(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get wireless settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the wireless settings.
  Future<void> saveWirelessSettings(
    String baseUrl,
    SessionModel session,
    WirelessSettingsModel config,
  ) async {
    try {
      await driver.saveWirelessSettings(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save wireless settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the wireless security settings.
  Future<WirelessSecurityModel> getWirelessSecurity(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWirelessSecurity(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get wireless security: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the wireless security settings.
  Future<void> saveWirelessSecurity(
    String baseUrl,
    SessionModel session,
    WirelessSecurityModel config,
  ) async {
    try {
      await driver.saveWirelessSecurity(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save wireless security: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the wireless MAC filter settings.
  Future<WirelessMacFilterModel> getWirelessMacFilter(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWirelessMacFilter(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get wireless MAC filter: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / updates a MAC filter rule configuration.
  Future<void> saveWirelessMacFilterRule(
    String baseUrl,
    SessionModel session,
    bool enabled,
    int ruleIndex,
  ) async {
    try {
      await driver.saveWirelessMacFilterRule(baseUrl, session, enabled, ruleIndex);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save wireless MAC filter rule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Adds a new MAC filter entry.
  Future<void> addWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    MacFilterEntry entry,
  ) async {
    try {
      await driver.addWirelessMacFilterEntry(baseUrl, session, entry);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to add MAC filter entry: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes a MAC filter entry.
  Future<void> deleteWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    String macAddress,
  ) async {
    try {
      await driver.deleteWirelessMacFilterEntry(baseUrl, session, macAddress);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete MAC filter entry: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the wireless advanced settings.
  Future<WirelessAdvancedModel> getWirelessAdvanced(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWirelessAdvanced(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get wireless advanced: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the wireless advanced settings.
  Future<void> saveWirelessAdvanced(
    String baseUrl,
    SessionModel session,
    WirelessAdvancedModel config,
  ) async {
    try {
      await driver.saveWirelessAdvanced(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save wireless advanced: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the wireless connected station statistics list.
  Future<List<WirelessStationEntry>> getWirelessStationList(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getWirelessStationList(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get wireless station list: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // DHCP
  // ---------------------------------------------------------------------------

  /// Retrieves the DHCP server settings.
  Future<DhcpSettingsModel> getDhcpSettings(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDhcpSettings(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get DHCP settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the DHCP server settings.
  Future<void> saveDhcpSettings(
    String baseUrl,
    SessionModel session,
    DhcpSettingsModel config,
  ) async {
    try {
      await driver.saveDhcpSettings(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save DHCP settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Returns the DHCP client lease list.
  Future<List<DhcpClientEntry>> getDhcpClientList(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDhcpClientList(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get DHCP client list: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Returns all DHCP static address reservations.
  Future<List<DhcpReservationEntry>> getDhcpReservations(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDhcpReservations(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get DHCP reservations: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Adds a new DHCP address reservation.
  Future<void> addDhcpReservation(
    String baseUrl,
    SessionModel session,
    DhcpReservationEntry entry,
  ) async {
    try {
      await driver.addDhcpReservation(baseUrl, session, entry);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to add DHCP reservation: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes a DHCP address reservation by MAC address.
  Future<void> deleteDhcpReservation(
    String baseUrl,
    SessionModel session,
    String macAddress,
  ) async {
    try {
      await driver.deleteDhcpReservation(baseUrl, session, macAddress);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete DHCP reservation: ${e.message}',
        code: e.code,
      );
    }
  }
}
