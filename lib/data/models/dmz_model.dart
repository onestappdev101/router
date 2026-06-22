/// DMZ host configuration model.
///
/// Parsed from `DMZInf` JS array on `/userRpm/DMZRpm.htm`:
/// Index 0 – enabled (1=on, 0=off)
/// Index 1 – dmzIp
class DmzModel {
  final bool enabled;
  final String dmzIp;

  const DmzModel({required this.enabled, required this.dmzIp});

  DmzModel copyWith({bool? enabled, String? dmzIp}) {
    return DmzModel(
      enabled: enabled ?? this.enabled,
      dmzIp: dmzIp ?? this.dmzIp,
    );
  }

  factory DmzModel.defaults() => const DmzModel(enabled: false, dmzIp: '0.0.0.0');
}
