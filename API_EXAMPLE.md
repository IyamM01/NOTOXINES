# Contoh Format JSON untuk API NOTOXINES

## N8N Webhook Configuration

**Webhook URL:** `https://n8n.pesenajadulu.my.id/webhook/34eed0e9-d0fd-423e-bc30-91b38b956d33`

**Method:** `GET`

**Headers:**

```
Content-Type: application/json
```

---

## 1. Dashboard Response Lengkap

**Response yang diharapkan dari webhook:**

```json
{
  "system_status": {
    "status": "Normal",
    "is_normal": true,
    "last_updated": "2025-11-05T10:30:00Z",
    "message": "Terakhir diperbarui: 2 menit yang lalu"
  },
  "monitoring_data": [
    {
      "name": "Amonia",
      "value": 2.0,
      "unit": "ppm",
      "status": "Normal",
      "is_normal": true
    },
    {
      "name": "HCHO",
      "value": 0.0,
      "unit": "ppm",
      "status": "Aman",
      "is_normal": true
    },
    {
      "name": "Kelembaban",
      "value": 5.0,
      "unit": "%",
      "status": "Normal",
      "is_normal": true
    },
    {
      "name": "MQ-135",
      "value": 1.0,
      "unit": "ppm",
      "status": "Stabil",
      "is_normal": true
    }
  ],
  "trend_data": [
    {
      "name": "CO",
      "unit": "ppm",
      "data_points": [
        { "timestamp": "2025-11-05T00:00:00Z", "value": 30.0 },
        { "timestamp": "2025-11-05T04:00:00Z", "value": 32.0 },
        { "timestamp": "2025-11-05T08:00:00Z", "value": 35.0 },
        { "timestamp": "2025-11-05T12:00:00Z", "value": 40.0 },
        { "timestamp": "2025-11-05T16:00:00Z", "value": 38.0 },
        { "timestamp": "2025-11-05T20:00:00Z", "value": 36.0 },
        { "timestamp": "2025-11-05T23:00:00Z", "value": 35.0 }
      ]
    },
    {
      "name": "Kelembaban",
      "unit": "%",
      "data_points": [
        { "timestamp": "2025-11-05T00:00:00Z", "value": 60.0 },
        { "timestamp": "2025-11-05T04:00:00Z", "value": 62.0 },
        { "timestamp": "2025-11-05T08:00:00Z", "value": 65.0 },
        { "timestamp": "2025-11-05T12:00:00Z", "value": 70.0 },
        { "timestamp": "2025-11-05T16:00:00Z", "value": 68.0 },
        { "timestamp": "2025-11-05T20:00:00Z", "value": 67.0 },
        { "timestamp": "2025-11-05T23:00:00Z", "value": 70.0 }
      ]
    }
  ]
}
```

## 2. Monitoring Data Only

**Endpoint:** `GET /api/monitoring`

```json
[
  {
    "name": "Amonia",
    "value": 2.0,
    "unit": "ppm",
    "status": "Normal",
    "is_normal": true
  },
  {
    "name": "HCHO",
    "value": 0.0,
    "unit": "ppm",
    "status": "Aman",
    "is_normal": true
  }
]
```

## 3. System Status Only

**Endpoint:** `GET /api/status`

```json
{
  "status": "Normal",
  "is_normal": true,
  "last_updated": "2025-11-05T10:30:00Z",
  "message": "Terakhir diperbarui: 2 menit yang lalu"
}
```

## 4. Trend Data Only

**Endpoint:** `GET /api/trends`

```json
[
  {
    "name": "CO",
    "unit": "ppm",
    "data_points": [
      { "timestamp": "2025-11-05T00:00:00Z", "value": 30.0 },
      { "timestamp": "2025-11-05T04:00:00Z", "value": 32.0 }
    ]
  }
]
```

## Cara Menggunakan di Flutter:

```dart
import 'services/api_service.dart';

// Di dalam widget/state class
final apiService = ApiService();

// Get all data
try {
  final data = await apiService.getDashboardData();
  print('Status: ${data.systemStatus.status}');
  print('Monitoring: ${data.monitoringData.length} items');
} catch (e) {
  print('Error: $e');
}

// Get monitoring only
try {
  final monitoring = await apiService.getMonitoringData();
  for (var item in monitoring) {
    print('${item.name}: ${item.value} ${item.unit}');
  }
} catch (e) {
  print('Error: $e');
}
```
