import 'package:cloud_firestore/cloud_firestore.dart';

class Foreman {
  final String id;
  final String name_en;
  final String name_ar;
  final String roundNumber;
  final String supervisorId;
  final List<String> vehicleDoorNumbers;
  final int totalAssignedLabour;
  final String phone;
  final String? areaId;

  Foreman({
    required this.id,
    this.name_en = '',
    this.name_ar = '',
    this.roundNumber = '',
    required this.supervisorId,
    this.vehicleDoorNumbers = const [],
    this.totalAssignedLabour = 0,
    required this.phone,
    this.areaId,
  });

  Map<String, dynamic> toJson() {
    return {
      'name_en': name_en,
      'name_ar': name_ar,
      'roundNumber': roundNumber,
      'supervisorId': supervisorId,
      'vehicleDoorNumbers': vehicleDoorNumbers,
      'totalAssignedLabour': totalAssignedLabour,
      'phone': phone,
      if (areaId != null) 'areaId': areaId,
    };
  }

  factory Foreman.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Foreman(
      id: doc.id,
      name_en: data['name_en'] ?? data['name'] ?? '',
      name_ar: data['name_ar'] ?? '',
      roundNumber: data['roundNumber'] ?? '',
      supervisorId: data['supervisorId'] ?? '',
      vehicleDoorNumbers: List<String>.from(data['vehicleDoorNumbers'] ?? []),
      totalAssignedLabour: data['totalAssignedLabour'] ?? 0,
      phone: data['phone'] ?? '',
      areaId: data['areaId'],
    );
  }

  factory Foreman.fromJson(Map<String, dynamic> json, String docId) {
    return Foreman(
      id: docId,
      name_en: json['name_en'] ?? json['name'] ?? '',
      name_ar: json['name_ar'] ?? '',
      roundNumber: json['roundNumber'] ?? '',
      supervisorId: json['supervisorId'] ?? '',
      vehicleDoorNumbers: List<String>.from(json['vehicleDoorNumbers'] ?? []),
      totalAssignedLabour: json['totalAssignedLabour'] ?? 0,
      phone: json['phone'] ?? '',
      areaId: json['areaId'],
    );
  }
}
