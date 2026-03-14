class SensorReading {
  final int id;
  final String deviceId;
  final String sensorType;
  final double value;
  final String? unit;
  final DateTime recordedAt;

  const SensorReading({
    required this.id,
    required this.deviceId,
    required this.sensorType,
    required this.value,
    this.unit,
    required this.recordedAt,
  });

  factory SensorReading.fromJson(Map<String, dynamic> j) => SensorReading(
        id: j['id'],
        deviceId: j['device_id'],
        sensorType: j['sensor_type'],
        value: (j['value'] as num).toDouble(),
        unit: j['unit'],
        recordedAt: DateTime.parse(j['recorded_at']),
      );
}


class ChartDataPoint {
  final DateTime timestamp;
  final double value;
  const ChartDataPoint({required this.timestamp, required this.value});

  factory ChartDataPoint.fromJson(Map<String, dynamic> j) => ChartDataPoint(
        timestamp: DateTime.parse(j['timestamp']),
        value: (j['value'] as num).toDouble(),
      );
}


class SensorChart {
  final String deviceId;
  final String sensorType;
  final String? unit;
  final List<ChartDataPoint> data;

  const SensorChart({
    required this.deviceId,
    required this.sensorType,
    this.unit,
    required this.data,
  });

  factory SensorChart.fromJson(Map<String, dynamic> j) => SensorChart(
        deviceId: j['device_id'],
        sensorType: j['sensor_type'],
        unit: j['unit'],
        data: (j['data'] as List)
            .map((d) => ChartDataPoint.fromJson(d))
            .toList(),
      );
}
