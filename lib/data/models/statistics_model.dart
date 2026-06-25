class StatisticsModel {
  final int connectedDevices;
  final int trafficUp;
  final int trafficDown;
  final int cpuUsage;
  final int memoryUsage;

  StatisticsModel({
    required this.connectedDevices,
    required this.trafficUp,
    required this.trafficDown,
    required this.cpuUsage,
    required this.memoryUsage,
  });
}
