/// Model untuk data point di chart
class ChartDataPoint {
  final DateTime timestamp;
  final double value;

  ChartDataPoint({required this.timestamp, required this.value});

  /// Convert JSON to ChartDataPoint object
  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    return ChartDataPoint(
      timestamp: DateTime.parse(json['timestamp'] as String),
      value: (json['value'] as num).toDouble(),
    );
  }

  /// Convert ChartDataPoint object to JSON
  Map<String, dynamic> toJson() {
    return {'timestamp': timestamp.toIso8601String(), 'value': value};
  }
}

/// Model untuk trend data (untuk chart 24 jam)
class TrendData {
  final String name;
  final List<ChartDataPoint> dataPoints;
  final String unit;

  TrendData({required this.name, required this.dataPoints, required this.unit});

  /// Convert JSON to TrendData object
  factory TrendData.fromJson(Map<String, dynamic> json) {
    return TrendData(
      name: json['name'] as String,
      dataPoints: (json['data_points'] as List)
          .map(
            (point) => ChartDataPoint.fromJson(point as Map<String, dynamic>),
          )
          .toList(),
      unit: json['unit'] as String,
    );
  }

  /// Convert TrendData object to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'data_points': dataPoints.map((point) => point.toJson()).toList(),
      'unit': unit,
    };
  }
}
