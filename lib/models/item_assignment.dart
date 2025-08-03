class ItemAssignment {
  final String id;
  final String itemName;
  final int quantity;
  final String foremanId;
  final String supervisorId;
  final DateTime dateAssigned;

  ItemAssignment({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.foremanId,
    required this.supervisorId,
    required this.dateAssigned,
  });

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'itemName': itemName,
      'quantity': quantity,
      'foremanId': foremanId,
      'supervisorId': supervisorId,
      'dateAssigned': dateAssigned.toIso8601String(),
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory ItemAssignment.fromJson(Map<String, dynamic> json, String docId) {
    return ItemAssignment(
      id: docId,
      itemName: json['itemName'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      foremanId: json['foremanId'] as String? ?? '',
      supervisorId: json['supervisorId'] as String? ?? '',
      dateAssigned: DateTime.parse(json['dateAssigned'] as String),
    );
  }
}
