import 'monitoring_data.dart';
import 'system_status.dart';
import 'trend_data.dart';

/// Model untuk response lengkap dari API dashboard
class DashboardResponse {
  final SystemStatus systemStatus;
  final List<MonitoringData> monitoringData;
  final List<TrendData> trendData;

  DashboardResponse({
    required this.systemStatus,
    required this.monitoringData,
    required this.trendData,
  });

  /// Convert JSON to DashboardResponse object
  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      systemStatus: SystemStatus.fromJson(
        json['system_status'] as Map<String, dynamic>,
      ),
      monitoringData: (json['monitoring_data'] as List)
          .map((data) => MonitoringData.fromJson(data as Map<String, dynamic>))
          .toList(),
      trendData: (json['trend_data'] as List)
          .map((data) => TrendData.fromJson(data as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Convert DashboardResponse object to JSON
  Map<String, dynamic> toJson() {
    return {
      'system_status': systemStatus.toJson(),
      'monitoring_data': monitoringData.map((data) => data.toJson()).toList(),
      'trend_data': trendData.map((data) => data.toJson()).toList(),
    };
  }
}
