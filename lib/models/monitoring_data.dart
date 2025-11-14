/// Model untuk data monitoring sensor
class MonitoringData {
  final String name;
  final double value;
  final String unit;
  final String status;
  final bool isNormal;

  MonitoringData({
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.isNormal,
  });

  /// Convert JSON to MonitoringData object
  factory MonitoringData.fromJson(Map<String, dynamic> json) {
    return MonitoringData(
      name: json['name'] as String,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      status: json['status'] as String,
      isNormal: json['is_normal'] as bool? ?? true,
    );
  }

  /// Convert MonitoringData object to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'value': value,
      'unit': unit,
      'status': status,
      'is_normal': isNormal,
    };
  }

  /// Copy with method untuk update data
  MonitoringData copyWith({
    String? name,
    double? value,
    String? unit,
    String? status,
    bool? isNormal,
  }) {
    return MonitoringData(
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      isNormal: isNormal ?? this.isNormal,
    );
  }
}
