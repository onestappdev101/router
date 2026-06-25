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
import 'package:onest_router_solution/data/models/virtual_server_entry.dart';
import 'package:onest_router_solution/data/models/port_trigger_entry.dart';
import 'package:onest_router_solution/data/models/dmz_model.dart';
import 'package:onest_router_solution/data/models/upnp_model.dart';
import 'package:onest_router_solution/data/models/parental_control_model.dart';
import 'package:onest_router_solution/data/models/ac_schedule_entry.dart';
import 'package:onest_router_solution/data/models/ac_target_entry.dart';
import 'package:onest_router_solution/data/models/ac_host_entry.dart';
import 'package:onest_router_solution/data/models/ac_rule_entry.dart';
import 'package:onest_router_solution/data/models/static_route_entry.dart';
import 'package:onest_router_solution/data/models/system_route_entry.dart';
import 'package:onest_router_solution/data/models/bandwidth_settings.dart';
import 'package:onest_router_solution/data/models/bandwidth_rule_entry.dart';
import 'package:onest_router_solution/data/models/arp_entry.dart';
import 'package:onest_router_solution/data/models/binding_entry.dart';
import 'package:onest_router_solution/data/models/ddns_config.dart';
import 'package:onest_router_solution/data/models/time_model.dart';
import 'package:onest_router_solution/data/models/software_upgrade_model.dart';
import 'package:onest_router_solution/data/models/backup_restore_model.dart';
import 'package:onest_router_solution/data/models/password_model.dart';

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

  // ---------------------------------------------------------------------------
  // Forwarding (Virtual Servers, Port Triggering, DMZ, UPnP)
  // ---------------------------------------------------------------------------

  /// Retrieves the list of virtual servers.
  Future<List<VirtualServerEntry>> getVirtualServers(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getVirtualServers(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get virtual servers: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds a virtual server entry.
  Future<void> saveVirtualServer(
    String baseUrl,
    SessionModel session,
    VirtualServerEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveVirtualServer(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save virtual server: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes a virtual server entry at the given index.
  Future<void> deleteVirtualServer(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteVirtualServer(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete virtual server: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all virtual server entries.
  Future<void> deleteAllVirtualServers(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllVirtualServers(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all virtual servers: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the list of port triggering entries.
  Future<List<PortTriggerEntry>> getPortTriggers(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getPortTriggers(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get port triggers: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds a port triggering entry.
  Future<void> savePortTrigger(
    String baseUrl,
    SessionModel session,
    PortTriggerEntry entry, {
    int? index,
  }) async {
    try {
      await driver.savePortTrigger(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save port trigger: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes a port triggering entry at the given index.
  Future<void> deletePortTrigger(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deletePortTrigger(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete port trigger: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all port triggering entries.
  Future<void> deleteAllPortTriggers(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllPortTriggers(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all port triggers: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the DMZ configuration.
  Future<DmzModel> getDmz(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDmz(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get DMZ settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves the DMZ configuration.
  Future<void> saveDmz(
    String baseUrl,
    SessionModel session,
    DmzModel config,
  ) async {
    try {
      await driver.saveDmz(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save DMZ settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the UPnP configuration (status + list).
  Future<UpnpModel> getUpnp(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getUpnp(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get UPnP settings: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Toggles UPnP state.
  Future<void> setUpnpEnabled(
    String baseUrl,
    SessionModel session,
    bool enabled,
  ) async {
    try {
      await driver.setUpnpEnabled(baseUrl, session, enabled);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to set UPnP status: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Parental Control
  // ---------------------------------------------------------------------------

  /// Retrieves Parental Control global configuration.
  Future<ParentalControlConfig> getParentalControlConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getParentalControlConfig(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get Parental Control config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves Parental Control global configuration.
  Future<void> saveParentalControlConfig(
    String baseUrl,
    SessionModel session,
    ParentalControlConfig config,
  ) async {
    try {
      await driver.saveParentalControlConfig(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save Parental Control config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves the list of Parental Control rules.
  Future<List<ParentalControlRule>> getParentalControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getParentalControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get Parental Control rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds a Parental Control rule at the given index.
  Future<void> saveParentalControlRule(
    String baseUrl,
    SessionModel session,
    ParentalControlRule rule, {
    int? index,
  }) async {
    try {
      await driver.saveParentalControlRule(baseUrl, session, rule, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save Parental Control rule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes a Parental Control rule at the given index.
  Future<void> deleteParentalControlRule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteParentalControlRule(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete Parental Control rule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all Parental Control rules.
  Future<void> deleteAllParentalControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllParentalControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all Parental Control rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves list of LAN devices (MAC, IP) from parental control page context.
  Future<List<Map<String, String>>> getLanDevicesForParentalControl(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getLanDevicesForParentalControl(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get LAN devices: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Access Control — Schedules
  // ---------------------------------------------------------------------------

  /// Retrieves the list of Access Control schedules.
  Future<List<AcScheduleEntry>> getAccessControlSchedules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlSchedules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC schedules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds an Access Control schedule entry.
  Future<void> saveAccessControlSchedule(
    String baseUrl,
    SessionModel session,
    AcScheduleEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveAccessControlSchedule(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save AC schedule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes an Access Control schedule at the given index.
  Future<void> deleteAccessControlSchedule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteAccessControlSchedule(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete AC schedule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all Access Control schedules.
  Future<void> deleteAllAccessControlSchedules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllAccessControlSchedules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all AC schedules: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Access Control — Targets
  // ---------------------------------------------------------------------------

  /// Retrieves the list of Access Control targets.
  Future<List<AcTargetEntry>> getAccessControlTargets(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlTargets(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC targets: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds an Access Control target entry.
  Future<void> saveAccessControlTarget(
    String baseUrl,
    SessionModel session,
    AcTargetEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveAccessControlTarget(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save AC target: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes an Access Control target at the given index.
  Future<void> deleteAccessControlTarget(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteAccessControlTarget(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete AC target: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all Access Control targets.
  Future<void> deleteAllAccessControlTargets(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllAccessControlTargets(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all AC targets: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Access Control — Hosts
  // ---------------------------------------------------------------------------

  /// Retrieves the list of Access Control hosts.
  Future<List<AcHostEntry>> getAccessControlHosts(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlHosts(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC hosts: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds an Access Control host entry.
  Future<void> saveAccessControlHost(
    String baseUrl,
    SessionModel session,
    AcHostEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveAccessControlHost(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save AC host: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes an Access Control host at the given index.
  Future<void> deleteAccessControlHost(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteAccessControlHost(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete AC host: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all Access Control hosts.
  Future<void> deleteAllAccessControlHosts(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllAccessControlHosts(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all AC hosts: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Access Control — Rules
  // ---------------------------------------------------------------------------

  /// Retrieves the list of Access Control rules.
  Future<List<AcRuleEntry>> getAccessControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Saves / adds an Access Control rule entry.
  Future<void> saveAccessControlRule(
    String baseUrl,
    SessionModel session,
    AcRuleEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveAccessControlRule(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save AC rule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes an Access Control rule at the given index.
  Future<void> deleteAccessControlRule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteAccessControlRule(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete AC rule: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Deletes all Access Control rules.
  Future<void> deleteAllAccessControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllAccessControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all AC rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Enables all Access Control rules.
  Future<void> enableAllAccessControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.enableAllAccessControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to enable all AC rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Disables all Access Control rules.
  Future<void> disableAllAccessControlRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.disableAllAccessControlRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to disable all AC rules: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Sets the global Access Control config.
  Future<void> setAccessControlGlobalConfig(
    String baseUrl,
    SessionModel session, {
    required bool enableCtrl,
    required int defRule,
  }) async {
    try {
      await driver.setAccessControlGlobalConfig(baseUrl, session, enableCtrl: enableCtrl, defRule: defRule);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to set AC global config: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves schedule names for the rule form dropdown.
  Future<List<String>> getAccessControlScheduleNames(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlScheduleNames(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC schedule names: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves host names for the rule form dropdown.
  Future<List<String>> getAccessControlHostNames(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlHostNames(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC host names: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Retrieves target names for the rule form dropdown.
  Future<List<String>> getAccessControlTargetNames(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getAccessControlTargetNames(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get AC target names: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Advanced Routing — Static Routing List
  // ---------------------------------------------------------------------------

  Future<List<StaticRouteEntry>> getStaticRoutes(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getStaticRoutes(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get static routes: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> saveStaticRoute(
    String baseUrl,
    SessionModel session,
    StaticRouteEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveStaticRoute(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save static route: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteStaticRoute(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteStaticRoute(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete static route: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteAllStaticRoutes(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllStaticRoutes(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all static routes: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> enableAllStaticRoutes(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.enableAllStaticRoutes(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to enable all static routes: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> disableAllStaticRoutes(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.disableAllStaticRoutes(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to disable all static routes: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Advanced Routing — System Routing Table
  // ---------------------------------------------------------------------------

  Future<List<SystemRouteEntry>> getSystemRoutes(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getSystemRoutes(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get system routes: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Bandwidth Control — Settings
  // ---------------------------------------------------------------------------

  Future<BandwidthSettings> getBandwidthSettings(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getBandwidthSettings(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get bandwidth settings: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> saveBandwidthSettings(
    String baseUrl,
    SessionModel session,
    BandwidthSettings settings,
  ) async {
    try {
      await driver.saveBandwidthSettings(baseUrl, session, settings);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save bandwidth settings: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Bandwidth Control — Rules
  // ---------------------------------------------------------------------------

  Future<List<BandwidthRuleEntry>> getBandwidthRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getBandwidthRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get bandwidth rules: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> saveBandwidthRule(
    String baseUrl,
    SessionModel session,
    BandwidthRuleEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveBandwidthRule(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save bandwidth rule: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteBandwidthRule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    try {
      await driver.deleteBandwidthRule(baseUrl, session, index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete bandwidth rule: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteAllBandwidthRules(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllBandwidthRules(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all bandwidth rules: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> enableBandwidthRule(
    String baseUrl,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    try {
      await driver.enableBandwidthRule(baseUrl, session, id: id, enabled: enabled);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to enable/disable bandwidth rule: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // IP & MAC Binding — ARP List
  // ---------------------------------------------------------------------------

  Future<List<ArpEntry>> getArpList(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getArpList(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get ARP list: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> bindArpEntry(
    String baseUrl,
    SessionModel session,
    String ip,
    String mac,
  ) async {
    try {
      await driver.bindArpEntry(baseUrl, session, ip, mac);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to bind ARP entry: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> unbindArpEntry(
    String baseUrl,
    SessionModel session,
    String ip,
    String mac,
  ) async {
    try {
      await driver.unbindArpEntry(baseUrl, session, ip, mac);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to unbind ARP entry: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // IP & MAC Binding — Binding Settings
  // ---------------------------------------------------------------------------

  Future<List<BindingEntry>> getBindingEntries(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getBindingEntries(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get binding entries: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> saveBindingEntry(
    String baseUrl,
    SessionModel session,
    BindingEntry entry, {
    int? index,
  }) async {
    try {
      await driver.saveBindingEntry(baseUrl, session, entry, index: index);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save binding entry: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteBindingEntry(
    String baseUrl,
    SessionModel session,
    int id,
  ) async {
    try {
      await driver.deleteBindingEntry(baseUrl, session, id);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete binding entry: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> deleteAllBindingEntries(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.deleteAllBindingEntries(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to delete all binding entries: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> enableAllBindingEntries(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.enableAllBindingEntries(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to enable all binding entries: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> disableAllBindingEntries(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.disableAllBindingEntries(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to disable all binding entries: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> enableBindingEntry(
    String baseUrl,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    try {
      await driver.enableBindingEntry(baseUrl, session, id: id, enabled: enabled);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to enable/disable binding entry: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Dynamic DNS
  // ---------------------------------------------------------------------------

  Future<DdnsConfig> getDdnsConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDdnsConfig(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get DDNS config: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> saveDdnsConfig(
    String baseUrl,
    SessionModel session,
    DdnsConfig config,
  ) async {
    try {
      await driver.saveDdnsConfig(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to save DDNS config: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> loginDdns(
    String baseUrl,
    SessionModel session,
    DdnsConfig config,
  ) async {
    try {
      await driver.loginDdns(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to login DDNS: ${e.message}',
        code: e.code,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // System Tools
  // ---------------------------------------------------------------------------

  Future<TimeModel> getSystemTime(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getSystemTime(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get system time: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> setSystemTime(
    String baseUrl,
    SessionModel session,
    TimeModel config,
  ) async {
    try {
      await driver.setSystemTime(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to set system time: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> getDiagnostics(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getDiagnostics(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get diagnostics: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> ping(
    String baseUrl,
    SessionModel session,
    String address,
  ) async {
    try {
      return await driver.ping(baseUrl, session, address);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Ping failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> traceroute(
    String baseUrl,
    SessionModel session,
    String address,
  ) async {
    try {
      return await driver.traceroute(baseUrl, session, address);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Traceroute failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> factoryReset(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.factoryReset(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Factory reset failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> getFirmwareUpgradeInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getFirmwareUpgradeInfo(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get firmware upgrade info: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> upgradeFirmware(
    String baseUrl,
    SessionModel session,
    SoftwareUpgradeModel config,
  ) async {
    try {
      await driver.upgradeFirmware(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Firmware upgrade failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> backupConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      await driver.backupConfig(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Config backup failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> restoreConfig(
    String baseUrl,
    SessionModel session,
    BackupRestoreModel config,
  ) async {
    try {
      await driver.restoreConfig(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Config restore failed: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> changeLoginPassword(
    String baseUrl,
    SessionModel session,
    PasswordModel config,
  ) async {
    try {
      await driver.changeLoginPassword(baseUrl, session, config);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to change password: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> getSystemLogs(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getSystemLogs(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get system logs: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<String> getSystemStatistics(
    String baseUrl,
    SessionModel session,
  ) async {
    try {
      return await driver.getSystemStatistics(baseUrl, session);
    } on DriverException catch (e) {
      throw NetworkException(
        message: 'Failed to get system statistics: ${e.message}',
        code: e.code,
      );
    }
  }
}
