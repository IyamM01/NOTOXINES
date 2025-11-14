import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/sensor_data.dart';
import 'chatbot_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  Timer? _autoRefreshTimer;

  // State variables
  bool _isLoading = true;
  String _errorMessage = '';
  SensorData? _sensorData;
  final int _refreshInterval = 5; // seconds
  DateTime? _lastUpdateTime;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  /// Start auto-refresh timer
  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(Duration(seconds: _refreshInterval), (
      timer,
    ) {
      if (mounted) {
        _fetchData(showLoading: false);
      }
    });
  }

  /// Fetch data from API
  Future<void> _fetchData({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    }

    try {
      final data = await _apiService.getSensorData();
      if (mounted) {
        setState(() {
          _sensorData = data;
          _isLoading = false;
          _lastUpdateTime = DateTime.now();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
        // Show error snackbar only on manual refresh
        if (showLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _fetchData,
              ),
            ),
          );
        }
      }
    }
  }

  /// Get last update time text
  String _getLastUpdateText() {
    if (_lastUpdateTime == null) return '-';

    final now = DateTime.now();
    final difference = now.difference(_lastUpdateTime!);

    if (difference.inSeconds < 2) {
      return 'Baru saja';
    } else if (difference.inSeconds < 60) {
      return '${difference.inSeconds} detik yang lalu';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return '${difference.inHours} jam yang lalu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/images/5.png', width: 32, height: 32),
            const SizedBox(width: 8),
            const Text(
              'NOTOXINES',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    ),
                  )
                : const Icon(Icons.refresh, color: Colors.black),
            onPressed: _isLoading ? null : _fetchData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        child: _isLoading && _sensorData == null
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Memuat data dari API...'),
                  ],
                ),
              )
            : _errorMessage.isNotEmpty && _sensorData == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Gagal memuat data',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _fetchData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status System Card
                    _buildStatusCard(),
                    const SizedBox(height: 24),

                    // Monitoring Real-time Section
                    const Text(
                      'Monitoring Real-time',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Monitoring Cards Grid
                    _buildMonitoringGrid(),
                    const SizedBox(height: 24),

                    // Trend Chart Section
                    _buildTrendChart(),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatbotPage()),
          );
        },
        backgroundColor: Colors.green,
        tooltip: 'Buka Chatbot',
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }

  Widget _buildStatusCard() {
    final isNormal = _sensorData?.isNormal ?? true;
    final statusColor = isNormal ? const Color(0xFF2ECC71) : Colors.red;
    final statusText = _sensorData?.status ?? 'Normal';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status Sistem',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Terakhir diperbarui: ${_getLastUpdateText()}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isNormal
                  ? Icons.check_circle_outline
                  : Icons.warning_amber_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonitoringGrid() {
    if (_sensorData == null) {
      return const Center(child: Text('Tidak ada data'));
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _buildMonitoringCard(
          icon: Icons.cloud_outlined,
          iconColor: Colors.red,
          title: 'Amonia',
          value: '${_sensorData!.amoniaValue} ppm',
        ),
        _buildMonitoringCard(
          icon: Icons.water_drop_outlined,
          iconColor: Colors.blue,
          title: 'HCHO',
          value: '${_sensorData!.hchoValue} ppm',
        ),
        _buildMonitoringCard(
          icon: Icons.thermostat_outlined,
          iconColor: Colors.orange,
          title: 'Kelembaban',
          value: '${_sensorData!.kelembaban}%',
        ),
        _buildMonitoringCard(
          icon: Icons.analytics_outlined,
          iconColor: Colors.orange,
          title: 'MQ-135',
          value: '${_sensorData!.mq135Value} ppm',
        ),
      ],
    );
  }

  Widget _buildTrendChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tren 24 Jam',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: _buildTrendChartCanvas()),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegend(Colors.red, 'Amonia (ppm)'),
              _buildLegend(Colors.blue, 'Kelembaban (%)'),
              _buildLegend(Colors.green, 'HCHO (ppm)'),
              _buildLegend(Colors.orange, 'MQ-135 (ppm)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChartCanvas() {
    return Container(
      padding: const EdgeInsets.only(right: 16, top: 8),
      child: CustomPaint(
        painter: SimpleTrendPainter(
          amoniaValue: _sensorData?.amoniaValue ?? 0,
          hchoValue: _sensorData?.hchoValue ?? 0,
          kelembaban: double.tryParse(_sensorData?.kelembaban ?? '0') ?? 0,
          mq135Value: _sensorData?.mq135Value ?? 0,
        ),
        child: Container(),
      ),
    );
  }

  Widget _buildMonitoringCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ),
            ],
          ),
          Center(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4), // Spacer untuk balance
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

// Simple custom painter for trend chart
class SimpleTrendPainter extends CustomPainter {
  final double amoniaValue;
  final double hchoValue;
  final double kelembaban;
  final double mq135Value;

  SimpleTrendPainter({
    required this.amoniaValue,
    required this.hchoValue,
    required this.kelembaban,
    required this.mq135Value,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Amonia data (red line) - simulate trend based on current value
    paint.color = Colors.red;
    final amoniaPath = Path();
    final amoniaPoints = _generateTrendPoints(amoniaValue, 7);
    amoniaPath.moveTo(0, _normalizeY(amoniaPoints[0], size.height));
    for (int i = 1; i < amoniaPoints.length; i++) {
      amoniaPath.lineTo(
        i * (size.width / (amoniaPoints.length - 1)),
        _normalizeY(amoniaPoints[i], size.height),
      );
    }
    canvas.drawPath(amoniaPath, paint);

    // HCHO data (green line)
    paint.color = Colors.green;
    final hchoPath = Path();
    final hchoPoints = _generateTrendPoints(hchoValue, 7);
    hchoPath.moveTo(0, _normalizeY(hchoPoints[0], size.height));
    for (int i = 1; i < hchoPoints.length; i++) {
      hchoPath.lineTo(
        i * (size.width / (hchoPoints.length - 1)),
        _normalizeY(hchoPoints[i], size.height),
      );
    }
    canvas.drawPath(hchoPath, paint);

    // Kelembaban data (blue line)
    paint.color = Colors.blue;
    final kelPath = Path();
    final kelPoints = _generateTrendPoints(kelembaban, 7);
    kelPath.moveTo(0, _normalizeY(kelPoints[0], size.height));
    for (int i = 1; i < kelPoints.length; i++) {
      kelPath.lineTo(
        i * (size.width / (kelPoints.length - 1)),
        _normalizeY(kelPoints[i], size.height),
      );
    }
    canvas.drawPath(kelPath, paint);

    // MQ-135 data (orange line)
    paint.color = Colors.orange;
    final mq135Path = Path();
    final mq135Points = _generateTrendPoints(mq135Value, 7);
    mq135Path.moveTo(0, _normalizeY(mq135Points[0], size.height));
    for (int i = 1; i < mq135Points.length; i++) {
      mq135Path.lineTo(
        i * (size.width / (mq135Points.length - 1)),
        _normalizeY(mq135Points[i], size.height),
      );
    }
    canvas.drawPath(mq135Path, paint);

    // Draw dots
    paint.style = PaintingStyle.fill;
    for (int i = 0; i < amoniaPoints.length; i++) {
      paint.color = Colors.red;
      canvas.drawCircle(
        Offset(
          i * (size.width / (amoniaPoints.length - 1)),
          _normalizeY(amoniaPoints[i], size.height),
        ),
        4,
        paint,
      );
      paint.color = Colors.green;
      canvas.drawCircle(
        Offset(
          i * (size.width / (hchoPoints.length - 1)),
          _normalizeY(hchoPoints[i], size.height),
        ),
        4,
        paint,
      );
      paint.color = Colors.blue;
      canvas.drawCircle(
        Offset(
          i * (size.width / (kelPoints.length - 1)),
          _normalizeY(kelPoints[i], size.height),
        ),
        4,
        paint,
      );
      paint.color = Colors.orange;
      canvas.drawCircle(
        Offset(
          i * (size.width / (mq135Points.length - 1)),
          _normalizeY(mq135Points[i], size.height),
        ),
        4,
        paint,
      );
    }
  }

  /// Normalize Y position for better visualization
  double _normalizeY(double value, double height) {
    // Map value (0-100) to canvas height with padding
    final maxValue = 100.0;
    final minValue = 0.0;
    final padding = height * 0.1; // 10% padding top and bottom

    final normalizedValue = ((value - minValue) / (maxValue - minValue)).clamp(
      0.0,
      1.0,
    );

    return height - (normalizedValue * (height - 2 * padding)) - padding;
  }

  /// Generate simulated trend points based on current value
  List<double> _generateTrendPoints(double currentValue, int count) {
    final points = <double>[];
    final baseValue = currentValue.clamp(0.0, 100.0);

    // Create slight variations around the current value
    for (int i = 0; i < count; i++) {
      final variation = ((i - count / 2) * 3)
          .toDouble(); // Small variation ±3 per step
      final value = (baseValue + variation).clamp(0.0, 100.0);
      points.add(value);
    }

    // Make sure last point is the current value
    points[points.length - 1] = baseValue;

    return points;
  }

  @override
  bool shouldRepaint(SimpleTrendPainter oldDelegate) {
    return oldDelegate.amoniaValue != amoniaValue ||
        oldDelegate.hchoValue != hchoValue ||
        oldDelegate.kelembaban != kelembaban ||
        oldDelegate.mq135Value != mq135Value;
  }
}
