import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_response.dart';
import '../models/monitoring_data.dart';
import '../models/system_status.dart';
import '../models/trend_data.dart';
import '../models/sensor_data.dart';

class ApiService {
  // N8N Webhook URL
  static const String webhookUrl =
      'https://n8n.pesenajadulu.my.id/webhook/data-sensor';

  /// Get data sensor real dari n8n (format actual)
  Future<SensorData> getSensorData() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body) as List;

        // Ambil data pertama dari array
        if (jsonData.isNotEmpty) {
          return SensorData.fromJson(jsonData[0] as Map<String, dynamic>);
        } else {
          throw Exception('No data available from API');
        }
      } else {
        throw Exception('Failed to load sensor data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sensor data: $e');
    }
  }

  /// Get semua data dashboard dari n8n webhook
  Future<DashboardResponse> getDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return DashboardResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load dashboard data: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching dashboard data: $e');
    }
  }

  /// Get monitoring data saja
  Future<List<MonitoringData>> getMonitoringData() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body) as List;
        return jsonData
            .map(
              (data) => MonitoringData.fromJson(data as Map<String, dynamic>),
            )
            .toList();
      } else {
        throw Exception('Failed to load monitoring data');
      }
    } catch (e) {
      throw Exception('Error fetching monitoring data: $e');
    }
  }

  /// Get system status saja
  Future<SystemStatus> getSystemStatus() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return SystemStatus.fromJson(jsonData);
      } else {
        throw Exception('Failed to load system status');
      }
    } catch (e) {
      throw Exception('Error fetching system status: $e');
    }
  }

  /// Get trend data untuk chart
  Future<List<TrendData>> getTrendData() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body) as List;
        return jsonData
            .map((data) => TrendData.fromJson(data as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load trend data');
      }
    } catch (e) {
      throw Exception('Error fetching trend data: $e');
    }
  }

  /// POST data (contoh untuk update settings)
  Future<bool> updateSettings(Map<String, dynamic> settings) async {
    try {
      final response = await http.post(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(settings),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error updating settings: $e');
    }
  }

  /// Test connection ke n8n webhook
  Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse(webhookUrl),
        headers: {'Content-Type': 'application/json'},
      );

      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'body': response.body,
        'message': response.statusCode == 200
            ? 'Connection successful'
            : 'Connection failed with status ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'statusCode': 0,
        'body': '',
        'message': 'Error: $e',
      };
    }
  }
}
