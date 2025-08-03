// lib/models/foreman.dart

class Foreman {
  final String id;
  String name;
  String roundNumber;
  String supervisorId;
  List<String> vehicleDoorNumbers; // <-- Nayi tabdeeli
  int totalAssignedLabour; // <-- Labour count field

  Foreman({
    required this.id,
    required this.name,
    this.roundNumber = '',
    required this.supervisorId,
    this.vehicleDoorNumbers = const [], // <-- Nayi tabdeeli
    this.totalAssignedLabour = 0, // <-- Default value
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'roundNumber': roundNumber,
      'supervisorId': supervisorId,
      'vehicleDoorNumbers': vehicleDoorNumbers,
      'totalAssignedLabour': totalAssignedLabour,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory Foreman.fromJson(Map<String, dynamic> json, String docId) {
    return Foreman(
      id: docId,
      name: json['name'] as String? ?? '',
      roundNumber: json['roundNumber'] as String? ?? '',
      supervisorId: json['supervisorId'] as String? ?? '',
      vehicleDoorNumbers: List<String>.from(json['vehicleDoorNumbers'] ?? []),
      totalAssignedLabour: json['totalAssignedLabour'] as int? ?? 0,
    );
  }
}
