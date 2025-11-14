/// Model untuk data sensor dari API n8n
class SensorData {
  final int id;
  final String amonia;
  final String hcho;
  final String kelembaban;
  final String mq135;
  final String status;
  final String? summary;
  final String? suggestion;
  final DateTime waktu;

  SensorData({
    required this.id,
    required this.amonia,
    required this.hcho,
    required this.kelembaban,
    required this.mq135,
    required this.status,
    this.summary,
    this.suggestion,
    required this.waktu,
  });

  /// Convert JSON to SensorData object
  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      id: json['id'] as int,
      // Handle both number and string types from API
      amonia: json['amonia'].toString(),
      hcho: json['hcho'].toString(),
      kelembaban: json['kelembaban'].toString(),
      mq135: json['mq135'].toString(),
      status: json['status'] as String,
      summary: json['summary'] as String?,
      suggestion: json['suggestion'] as String?,
      waktu: DateTime.parse(json['waktu'] as String),
    );
  }

  /// Convert SensorData object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amonia': amonia,
      'hcho': hcho,
      'kelembaban': kelembaban,
      'mq135': mq135,
      'status': status,
      'summary': summary,
      'suggestion': suggestion,
      'waktu': waktu.toIso8601String(),
    };
  }

  /// Helper untuk mendapatkan nilai numerik
  double get amoniaValue => double.tryParse(amonia) ?? 0.0;
  double get hchoValue => double.tryParse(hcho) ?? 0.0;
  double get kelembabanValue => double.tryParse(kelembaban) ?? 0.0;
  double get mq135Value => double.tryParse(mq135) ?? 0.0;

  /// Check apakah status normal
  bool get isNormal =>
      status.toLowerCase() != 'berbahaya' && status.toLowerCase() != 'bahaya';

  /// Format waktu untuk display
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(waktu);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else {
      return '${difference.inDays} hari yang lalu';
    }
  }
}
