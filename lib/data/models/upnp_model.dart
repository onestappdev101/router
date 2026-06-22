/// UPnP configuration model.
///
/// Parsed from `uPnPPara` JS array on `/userRpm/UpnpCfgRpm.htm`:
/// Index 0 – enabled (1=on, 0=off)
///
/// Each UPnP port mapping entry (from `uPnPList`): externalPort, protocol, internalPort, ip, status
class UpnpModel {
  final bool enabled;
  final List<UpnpPortEntry> portMappings;

  const UpnpModel({required this.enabled, required this.portMappings});

  factory UpnpModel.defaults() => const UpnpModel(enabled: true, portMappings: []);
}

class UpnpPortEntry {
  final String description;
  final String externalPort;
  final String protocol;
  final String internalPort;
  final String ipAddress;
  final String status;

  const UpnpPortEntry({
    required this.description,
    required this.externalPort,
    required this.protocol,
    required this.internalPort,
    required this.ipAddress,
    required this.status,
  });
}
