class Driver {
  final String id;
  String name_en;
  String name_ar;
  String area;
  String iqamaNumber;
  int totalWorkDays;
  final String? supervisorId;

  Driver({
    required this.id,
    this.name_en = '',
    this.name_ar = '',
    this.area = '',
    this.iqamaNumber = '',
    this.totalWorkDays = 0,
    this.supervisorId,
  });

  Map<String, dynamic> toJson() {
    return {
      'name_en': name_en,
      'name_ar': name_ar,
      'area': area,
      'iqamaNumber': iqamaNumber,
      'totalWorkDays': totalWorkDays,
      'supervisorId': supervisorId,
    };
  }

  factory Driver.fromJson(Map<String, dynamic> json, String docId) {
    return Driver(
      id: docId,
      name_en: json['name_en'] ?? json['name'] ?? '',
      name_ar: json['name_ar'] ?? '',
      area: json['area'] ?? '',
      iqamaNumber: json['iqamaNumber'] ?? '',
      totalWorkDays: json['totalWorkDays'] ?? 0,
      supervisorId: json['supervisorId'],
    );
  }
}
