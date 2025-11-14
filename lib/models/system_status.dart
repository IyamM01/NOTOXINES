/// Model untuk status sistem
class SystemStatus {
  final String status;
  final bool isNormal;
  final String lastUpdated;
  final String? message;

  SystemStatus({
    required this.status,
    required this.isNormal,
    required this.lastUpdated,
    this.message,
  });

  /// Convert JSON to SystemStatus object
  factory SystemStatus.fromJson(Map<String, dynamic> json) {
    return SystemStatus(
      status: json['status'] as String,
      isNormal: json['is_normal'] as bool? ?? true,
      lastUpdated: json['last_updated'] as String,
      message: json['message'] as String?,
    );
  }

  /// Convert SystemStatus object to JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'is_normal': isNormal,
      'last_updated': lastUpdated,
      if (message != null) 'message': message,
    };
  }

  /// Copy with method
  SystemStatus copyWith({
    String? status,
    bool? isNormal,
    String? lastUpdated,
    String? message,
  }) {
    return SystemStatus(
      status: status ?? this.status,
      isNormal: isNormal ?? this.isNormal,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      message: message ?? this.message,
    );
  }
}
