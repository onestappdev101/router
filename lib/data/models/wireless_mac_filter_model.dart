class MacFilterEntry {
  final String macAddress;
  final String description;
  final bool enabled;

  const MacFilterEntry({
    required this.macAddress,
    required this.description,
    required this.enabled,
  });

  factory MacFilterEntry.fromJson(Map<String, dynamic> json) {
    return MacFilterEntry(
      macAddress: json['macAddress'] as String? ?? '',
      description: json['description'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'macAddress': macAddress,
      'description': description,
      'enabled': enabled,
    };
  }

  MacFilterEntry copyWith({
    String? macAddress,
    String? description,
    bool? enabled,
  }) {
    return MacFilterEntry(
      macAddress: macAddress ?? this.macAddress,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
    );
  }
}

class WirelessMacFilterModel {
  final bool enabled;
  final int ruleIndex; // 0=Allow, 1=Deny
  final List<MacFilterEntry> entries;

  const WirelessMacFilterModel({
    required this.enabled,
    required this.ruleIndex,
    required this.entries,
  });

  factory WirelessMacFilterModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] as List<dynamic>? ?? [];
    final entriesList = rawEntries
        .map((e) => MacFilterEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    return WirelessMacFilterModel(
      enabled: json['enabled'] as bool? ?? false,
      ruleIndex: json['ruleIndex'] as int? ?? 1, // Default Deny
      entries: entriesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'ruleIndex': ruleIndex,
      'entries': entries.map((e) => e.toJson()).toList(),
    };
  }

  WirelessMacFilterModel copyWith({
    bool? enabled,
    int? ruleIndex,
    List<MacFilterEntry>? entries,
  }) {
    return WirelessMacFilterModel(
      enabled: enabled ?? this.enabled,
      ruleIndex: ruleIndex ?? this.ruleIndex,
      entries: entries ?? this.entries,
    );
  }
}
