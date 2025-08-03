class Vehicle {
  final String id;
  String vehicleType;
  String doorNumber;
  String area;
  String plateNumber;
  double vehicleWeight;
  bool inWorkshop;
  DateTime? workshopDate;
  List<String> roundIDs;
  String? assignedDriverId;
  String? assignedSupervisorId;
  String? assignedForemanId;

  Vehicle({
    required this.id,
    this.vehicleType = '',
    this.doorNumber = '',
    this.area = '',
    this.plateNumber = '',
    this.vehicleWeight = 0.0,
    this.inWorkshop = false,
    this.workshopDate,
    this.roundIDs = const [],
    this.assignedDriverId,
    this.assignedSupervisorId,
    this.assignedForemanId,
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'vehicleType': vehicleType,
      'doorNumber': doorNumber,
      'area': area,
      'plateNumber': plateNumber,
      'vehicleWeight': vehicleWeight,
      'inWorkshop': inWorkshop,
      'workshopDate': workshopDate?.toIso8601String(),
      'roundIDs': roundIDs,
      'assignedDriverId': assignedDriverId,
      'assignedSupervisorId': assignedSupervisorId,
      'assignedForemanId': assignedForemanId,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory Vehicle.fromJson(Map<String, dynamic> json, String docId) {
    return Vehicle(
      id: docId,
      vehicleType: json['vehicleType'] as String? ?? '',
      doorNumber: json['doorNumber'] as String? ?? '',
      area: json['area'] as String? ?? '',
      plateNumber: json['plateNumber'] as String? ?? '',
      vehicleWeight: (json['vehicleWeight'] as num?)?.toDouble() ?? 0.0,
      inWorkshop: json['inWorkshop'] as bool? ?? false,
      workshopDate: json['workshopDate'] != null
          ? DateTime.parse(json['workshopDate'] as String)
          : null,
      roundIDs: List<String>.from(json['roundIDs'] ?? []),
      assignedDriverId: json['assignedDriverId'] as String?,
      assignedSupervisorId: json['assignedSupervisorId'] as String?,
      assignedForemanId: json['assignedForemanId'] as String?,
    );
  }
}
