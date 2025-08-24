enum ComplaintType { Amana, MWMSR }

enum ComplaintStatus { Pending, Solved }

class Complaint {
  final String id;
  final ComplaintType type;
  final String complaintNumber;
String? supervisorId;
  ComplaintStatus status;
  final DateTime dateReceived;
  DateTime? dateSolved;
  final int totalReceived;  // The actual property name in your model
  final int totalSolved;
  

  Complaint({
    required this.id,
    required this.type,
    required this.complaintNumber,
    required this.supervisorId,
    this.status = ComplaintStatus.Pending,
    required this.dateReceived,
    this.dateSolved,
    this.totalReceived = 0,
    this.totalSolved = 0,
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'complaintNumber': complaintNumber,
      'supervisorId': supervisorId,
      'status': status.name,
      'dateReceived': dateReceived.toIso8601String(),
      'dateSolved': dateSolved?.toIso8601String(),
      'totalReceived': totalReceived,
      'totalSolved': totalSolved,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory Complaint.fromJson(Map<String, dynamic> json, String docId) {
    return Complaint(
      id: docId,
      type: ComplaintType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ComplaintType.Amana,
      ),
      complaintNumber: json['complaintNumber'] as String? ?? '',
      supervisorId: json['supervisorId'] as String? ?? '',
      status: ComplaintStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ComplaintStatus.Pending,
      ),
      dateReceived: DateTime.parse(json['dateReceived'] as String),
      dateSolved: json['dateSolved'] != null
          ? DateTime.parse(json['dateSolved'] as String)
          : null,
      totalReceived: json['totalReceived'] as int? ?? 0,
      totalSolved: json['totalSolved'] as int? ?? 0,
    );
    
  }
}
