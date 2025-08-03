class AttendanceLog {
  final String id;
  final String supervisorId;
  final DateTime timestamp;
  final double latitude;
  final double longitude;

  AttendanceLog({
    required this.id,
    required this.supervisorId,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'supervisorId': supervisorId,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory AttendanceLog.fromJson(Map<String, dynamic> json, String docId) {
    return AttendanceLog(
      id: docId,
      supervisorId: json['supervisorId'] as String? ?? '',
      timestamp: DateTime.parse(json['timestamp'] as String),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
