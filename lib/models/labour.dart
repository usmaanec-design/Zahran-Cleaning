class Labour {
  final String id;
  String name;
  String foremanId; // یہ بتانے کے لیے کہ یہ کس فورمین کے ماتحت ہے

  Labour({required this.id, required this.name, required this.foremanId});

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {'name': name, 'foremanId': foremanId};
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory Labour.fromJson(Map<String, dynamic> json, String docId) {
    return Labour(
      id: docId,
      name: json['name'] as String? ?? '',
      foremanId: json['foremanId'] as String? ?? '',
    );
  }
}
