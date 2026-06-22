import 'package:onest_router_solution/data/models/auth_result_model.dart';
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

  // ---------------------------------------------------------------------------
  // Network Configs (WAN, LAN, MAC Clone)
  // ---------------------------------------------------------------------------

  /// Retrieves the detailed WAN configuration.
  Future<WanConfigModel> getWanConfig(String baseUrl, SessionModel session);

  /// Saves the detailed WAN configuration.
  Future<void> saveWanConfig(
    String baseUrl,
    SessionModel session,
    WanConfigModel config,
  );

  /// Retrieves the LAN configuration.
  Future<LanConfigModel> getLanConfig(String baseUrl, SessionModel session);

  /// Saves the LAN configuration.
  Future<void> saveLanConfig(
    String baseUrl,
    SessionModel session,
    LanConfigModel config,
  );

  /// Retrieves the MAC Clone settings.
  Future<MacCloneModel> getMacClone(String baseUrl, SessionModel session);

  /// Saves the MAC Clone WAN MAC address.
  Future<void> saveMacClone(
    String baseUrl,
    SessionModel session,
    String wanMac,
  );

  // ---------------------------------------------------------------------------
  // Wireless Configs (Settings, Security, MAC Filtering, Advanced, Statistics)
  // ---------------------------------------------------------------------------

  /// Retrieves the wireless settings.
  Future<WirelessSettingsModel> getWirelessSettings(String baseUrl, SessionModel session);

  /// Saves the wireless settings.
  Future<void> saveWirelessSettings(
    String baseUrl,
    SessionModel session,
    WirelessSettingsModel config,
  );

  /// Retrieves the wireless security settings.
  Future<WirelessSecurityModel> getWirelessSecurity(String baseUrl, SessionModel session);

  /// Saves the wireless security settings.
  Future<void> saveWirelessSecurity(
    String baseUrl,
    SessionModel session,
    WirelessSecurityModel config,
  );

  /// Retrieves the wireless MAC filter settings.
  Future<WirelessMacFilterModel> getWirelessMacFilter(String baseUrl, SessionModel session);

  /// Saves / updates a MAC filter rule configuration.
  Future<void> saveWirelessMacFilterRule(
    String baseUrl,
    SessionModel session,
    bool enabled,
    int ruleIndex,
  );

  /// Adds a new MAC filter entry.
  Future<void> addWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    MacFilterEntry entry,
  );

  /// Deletes a MAC filter entry.
  Future<void> deleteWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    String macAddress,
  );

  /// Retrieves the wireless advanced settings.
  Future<WirelessAdvancedModel> getWirelessAdvanced(String baseUrl, SessionModel session);

  /// Saves the wireless advanced settings.
  Future<void> saveWirelessAdvanced(
    String baseUrl,
    SessionModel session,
    WirelessAdvancedModel config,
  );

  /// Retrieves the wireless connected station statistics list.
  Future<List<WirelessStationEntry>> getWirelessStationList(String baseUrl, SessionModel session);

  // ---------------------------------------------------------------------------
  // DHCP
  // ---------------------------------------------------------------------------

  /// Retrieves the DHCP server settings.
  Future<DhcpSettingsModel> getDhcpSettings(String baseUrl, SessionModel session);

  /// Saves the DHCP server settings.
  Future<void> saveDhcpSettings(
    String baseUrl,
    SessionModel session,
    DhcpSettingsModel config,
  );

  /// Returns all DHCP dynamic lease entries (client list).
  Future<List<DhcpClientEntry>> getDhcpClientList(String baseUrl, SessionModel session);

  /// Returns all DHCP static address reservations.
  Future<List<DhcpReservationEntry>> getDhcpReservations(String baseUrl, SessionModel session);

  /// Adds a new DHCP address reservation entry.
  Future<void> addDhcpReservation(
    String baseUrl,
    SessionModel session,
    DhcpReservationEntry entry,
  );

  /// Deletes a DHCP address reservation by MAC address.
  Future<void> deleteDhcpReservation(
    String baseUrl,
    SessionModel session,
    String macAddress,
  );
}
