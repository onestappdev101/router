class AcRuleEntry {
  final String name;
  final int hostIndex; // 255 = Any, 0..N = specific host
  final int targetIndex; // 255 = Any, 0..N = specific target
  final int scheduleIndex; // 255 = Any, 0..N = specific schedule
  final String hostName;
  final String targetName;
  final String scheduleName;
  final bool enabled;

  const AcRuleEntry({
    required this.name,
    required this.hostIndex,
    required this.targetIndex,
    required this.scheduleIndex,
    required this.hostName,
    required this.targetName,
    required this.scheduleName,
    required this.enabled,
  });

  String get hostLabel => hostIndex == 255 ? 'Any Host' : hostName;
  String get targetLabel => targetIndex == 255 ? 'Any Target' : targetName;
  String get scheduleLabel => scheduleIndex == 255 ? 'Any Time' : scheduleName;
}
