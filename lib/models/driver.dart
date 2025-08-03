class Driver {
  final String id;
  String name;
  String area;
  String iqamaNumber;
  int totalWorkDays;

  Driver({
    required this.id,
    required this.name,
    this.area = '',
    this.iqamaNumber = '',
    this.totalWorkDays = 0,
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'area': area,
      'iqamaNumber': iqamaNumber,
      'totalWorkDays': totalWorkDays,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory Driver.fromJson(Map<String, dynamic> json, String docId) {
    return Driver(
      id: docId,
      name: json['name'] as String? ?? '',
      area: json['area'] as String? ?? '',
      iqamaNumber: json['iqamaNumber'] as String? ?? '',
      totalWorkDays: json['totalWorkDays'] as int? ?? 0,
    );
  }
}
