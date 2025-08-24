class ItemAssignment {
  final String id;
  final String itemName;
  final int quantity;
  final String foremanId;
  final String supervisorId;
  final DateTime dateAssigned;
  final String itemId;

  ItemAssignment({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.foremanId,
    required this.supervisorId,
    required this.dateAssigned,
    required this.itemId,
  });

  // Add the copyWith method here
  ItemAssignment copyWith({
    String? id,
    String? itemName,
    int? quantity,
    String? foremanId,
    String? supervisorId,
    DateTime? dateAssigned,
    String? itemId,
  }) {
    return ItemAssignment(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      foremanId: foremanId ?? this.foremanId,
      supervisorId: supervisorId ?? this.supervisorId,
      dateAssigned: dateAssigned ?? this.dateAssigned,
      itemId: itemId ?? this.itemId,
    );
  }

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'itemName': itemName,
      'quantity': quantity,
      'foremanId': foremanId,
      'supervisorId': supervisorId,
      'dateAssigned': dateAssigned.toIso8601String(),
      'itemId': itemId,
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
      itemId: json['itemId'] as String? ?? '',
    );
  }
}