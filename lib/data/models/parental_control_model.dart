class ParentalControlConfig {
  final bool enabled;
  final String parentMac;
  final String managingMac;

  const ParentalControlConfig({
    required this.enabled,
    required this.parentMac,
    required this.managingMac,
  });

  ParentalControlConfig copyWith({
    bool? enabled,
    String? parentMac,
    String? managingMac,
  }) {
    return ParentalControlConfig(
      enabled: enabled ?? this.enabled,
      parentMac: parentMac ?? this.parentMac,
      managingMac: managingMac ?? this.managingMac,
    );
  }

  factory ParentalControlConfig.defaults() => const ParentalControlConfig(
        enabled: false,
        parentMac: '',
        managingMac: '',
      );
}

class ParentalControlRule {
  final String childMac;
  final String description;
  final int scheduleIndex; // 255 = permanent
  final String scheduleName;
  final bool enabled;
  final List<String> urls;

  const ParentalControlRule({
    required this.childMac,
    required this.description,
    required this.scheduleIndex,
    required this.scheduleName,
    required this.enabled,
    required this.urls,
  });

  ParentalControlRule copyWith({
    String? childMac,
    String? description,
    int? scheduleIndex,
    String? scheduleName,
    bool? enabled,
    List<String>? urls,
  }) {
    return ParentalControlRule(
      childMac: childMac ?? this.childMac,
      description: description ?? this.description,
      scheduleIndex: scheduleIndex ?? this.scheduleIndex,
      scheduleName: scheduleName ?? this.scheduleName,
      enabled: enabled ?? this.enabled,
      urls: urls ?? this.urls,
    );
  }

  factory ParentalControlRule.defaults() => const ParentalControlRule(
        childMac: '',
        description: '',
        scheduleIndex: 255,
        scheduleName: 'Permanent',
        enabled: true,
        urls: [],
      );
}
