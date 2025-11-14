import 'package:flutter/material.dart';
import 'services/api_service.dart';

/// Widget untuk test koneksi API n8n
class ApiTestPage extends StatefulWidget {
  const ApiTestPage({super.key});

  @override
  State<ApiTestPage> createState() => _ApiTestPageState();
}

class _ApiTestPageState extends State<ApiTestPage> {
  final apiService = ApiService();
  bool isLoading = false;
  String result = 'Tekan tombol untuk test koneksi';

  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      result = 'Menghubungi webhook...';
    });

    try {
      final response = await apiService.testConnection();
      setState(() {
        isLoading = false;
        result =
            '''
Status: ${response['success'] ? '✅ Berhasil' : '❌ Gagal'}
Status Code: ${response['statusCode']}
Message: ${response['message']}

Response Body:
${response['body']}
        ''';
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        result = 'Error: $e';
      });
    }
  }

  Future<void> testGetSensorData() async {
    setState(() {
      isLoading = true;
      result = 'Mengambil data sensor...';
    });

    try {
      final data = await apiService.getSensorData();
      setState(() {
        isLoading = false;
        result =
            '''
✅ Data Sensor Berhasil Diambil!

ID: ${data.id}
Status: ${data.status} (${data.isNormal ? 'Normal' : 'Berbahaya'})
Waktu: ${data.waktu}
Update: ${data.formattedTime}

Data Sensor:
- Amonia: ${data.amonia} ppm (${data.amoniaValue})
- HCHO: ${data.hcho} ppm (${data.hchoValue})
- Kelembaban: ${data.kelembaban}% (${data.kelembabanValue})
- MQ-135: ${data.mq135} ppm (${data.mq135Value})
        ''';
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        result = '❌ Error: $e';
      });
    }
  }

  Future<void> testGetDashboard() async {
    setState(() {
      isLoading = true;
      result = 'Mengambil data dashboard...';
    });

    try {
      final data = await apiService.getDashboardData();
      setState(() {
        isLoading = false;
        result =
            '''
✅ Data Dashboard Berhasil Diambil!

Status Sistem: ${data.systemStatus.status}
Is Normal: ${data.systemStatus.isNormal}
Last Updated: ${data.systemStatus.lastUpdated}

Monitoring Data (${data.monitoringData.length} items):
${data.monitoringData.map((m) => '- ${m.name}: ${m.value} ${m.unit} (${m.status})').join('\n')}

Trend Data (${data.trendData.length} series):
${data.trendData.map((t) => '- ${t.name}: ${t.dataPoints.length} data points').join('\n')}
        ''';
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        result = '❌ Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test API n8n'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Webhook URL:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ApiService.webhookUrl,
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: isLoading ? null : testConnection,
              icon: const Icon(Icons.wifi),
              label: const Text('Test Connection'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: isLoading ? null : testGetSensorData,
              icon: const Icon(Icons.sensors),
              label: const Text('Get Sensor Data (Real)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: isLoading ? null : testGetDashboard,
              icon: const Icon(Icons.dashboard),
              label: const Text('Get Dashboard Data (Old)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Result:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Text(
                          result,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
