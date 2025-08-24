class Vehicle {
  final String id;
  String vehicleType;
  String doorNumber;
  String? roundNumber1;
  String? roundNumber2;
  String area;
  String plateNumber;
  double vehicleWeight;
  bool inWorkshop;
  DateTime? workshopDate;
  List<String> roundIDs;
  String? assignedDriverId;
  String? assignedSupervisorId;
  String? assignedForemanId;
  String? supervisorId;
  
  // New labour fields
  String? labour1Name;
  String? labour1Iqama;
  String? labour2Name;
  String? labour2Iqama;

  Vehicle({
    required this.id,
    this.vehicleType = '',
    this.doorNumber = '',
    this.roundNumber1 = '',
    this.roundNumber2 = '',
    this.area = '',
    this.plateNumber = '',
    this.vehicleWeight = 0.0,
    this.inWorkshop = false,
    this.workshopDate,
    this.roundIDs = const [],
    this.assignedDriverId,
    this.assignedSupervisorId,
    this.assignedForemanId,
    this.supervisorId,
    this.labour1Name,
    this.labour1Iqama,
    this.labour2Name,
    this.labour2Iqama,
  });

  Map<String, dynamic> toJson() {
    return {
      'vehicleType': vehicleType,
      'doorNumber': doorNumber,
      'area': area,
      'roundNumber1': roundNumber1,
      'roundNumber2': roundNumber2,
      'plateNumber': plateNumber,
      'vehicleWeight': vehicleWeight,
      'inWorkshop': inWorkshop,
      'workshopDate': workshopDate?.toIso8601String(),
      'roundIDs': roundIDs,
      'assignedDriverId': assignedDriverId,
      'assignedSupervisorId': assignedSupervisorId,
      'assignedForemanId': assignedForemanId,
      'supervisorId': supervisorId,
      'labour1Name': labour1Name,
      'labour1Iqama': labour1Iqama,
      'labour2Name': labour2Name,
      'labour2Iqama': labour2Iqama,
    };
  }

  factory Vehicle.fromJson(Map<String, dynamic> json, String docId) {
    return Vehicle(
      id: docId,
      vehicleType: json['vehicleType'] as String? ?? '',
      doorNumber: json['doorNumber'] as String? ?? '',
      roundNumber1: json['roundNumber1'] as String? ?? '',
      roundNumber2: json['roundNumber2'] as String? ?? '',
      area: json['area'] as String? ?? '',
      plateNumber: json['plateNumber'] as String? ?? '',
      vehicleWeight: (json['vehicleWeight'] as num?)?.toDouble() ?? 0.0,
      inWorkshop: json['inWorkshop'] as bool? ?? false,
      workshopDate: json['workshopDate'] != null
          ? DateTime.tryParse(json['workshopDate'] as String)
          : null,
      roundIDs: List<String>.from(json['roundIDs'] ?? []),
      assignedDriverId: json['assignedDriverId'] as String?,
      assignedSupervisorId: json['assignedSupervisorId'] as String?,
      assignedForemanId: json['assignedForemanId'] as String?,
      supervisorId: json['supervisorId'] as String?,
      labour1Name: json['labour1Name'] as String?,
      labour1Iqama: json['labour1Iqama'] as String?,
      labour2Name: json['labour2Name'] as String?,
      labour2Iqama: json['labour2Iqama'] as String?,
    );
  }
}