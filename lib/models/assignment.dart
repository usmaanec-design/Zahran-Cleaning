import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore ke Timestamp ke liye isay import karein

class Assignment {
  final String id;
  final String itemId;
  final String foremanId;
  int quantityAssigned;
  final DateTime dateAssigned;
  DateTime? dateReturned;
  int quantityUsed;

  Assignment({
    required this.id,
    required this.itemId,
    required this.foremanId,
    required this.quantityAssigned,
    required this.dateAssigned,
    this.dateReturned,
    this.quantityUsed = 0,
  });

  // Get remaining quantity for this assignment
  int get remainingQuantity => quantityAssigned - quantityUsed;

  // Check if assignment is active (not returned)
  bool get isActive => dateReturned == null;

  // --- NAYA CODE ---

  // 1. Data ko Firestore par bhejne ke liye
  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'foremanId': foremanId,
      'quantityAssigned': quantityAssigned,
      'dateAssigned': dateAssigned, // Firestore isay Timestamp mein badal dega
      'dateReturned': dateReturned,
      'quantityUsed': quantityUsed,
    };
  }

  // 2. Firestore se data hasil karne ke liye
  factory Assignment.fromJson(Map<String, dynamic> json, String docId) {
    return Assignment(
      id: docId,
      itemId: json['itemId'] as String? ?? '',
      foremanId: json['foremanId'] as String? ?? '',
      quantityAssigned: json['quantityAssigned'] as int? ?? 0,
      // Firestore se Timestamp ko wapas DateTime mein badalna
      dateAssigned: (json['dateAssigned'] as Timestamp).toDate(),
      dateReturned: (json['dateReturned'] as Timestamp?)
          ?.toDate(), // Nullable date ke liye
      quantityUsed: json['quantityUsed'] as int? ?? 0,
    );
  }
}
