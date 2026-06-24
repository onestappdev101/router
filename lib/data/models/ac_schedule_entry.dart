class AcScheduleEntry {
  final String name;
  final int dayMask; // bitmask: Sun=1, Mon=2, Tue=4, Wed=8, Thu=16, Fri=32, Sat=64
  final String startTime; // HHMM format
  final String endTime; // HHMM format

  const AcScheduleEntry({
    required this.name,
    required this.dayMask,
    required this.startTime,
    required this.endTime,
  });

  String get daysLabel {
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final selected = <String>[];
    for (int i = 0; i < 7; i++) {
      if (dayMask & (1 << i) != 0) selected.add(dayNames[i]);
    }
    return selected.isEmpty ? 'None' : selected.join(', ');
  }

  String get timeLabel => '$startTime - $endTime';
}
