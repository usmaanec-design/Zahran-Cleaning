// lib/models/inventory_item.dart
class InventoryItem {
  final String id;
  String name;
  String category;
  int totalQuantity; // Total quantity in stock
  String? supervisorId;
  String? foremanId;
  final String itemId;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.totalQuantity,
    this.supervisorId,
    this.foremanId,
    required this.itemId,
  });

  // Get available quantity (total - assigned)
  int get availableQuantity => totalQuantity;

  // Get assigned quantity (calculated from assignments)
  int get assignedQuantity => 0; // This will be calculated in provider

  // 1. Data ko Firestore par bhejne ke liye yeh function shamil karein
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'totalQuantity': totalQuantity,
      'supervisorId': supervisorId,
      'foremanId': foremanId,
    };
  }

  // 2. Firestore se data hasil karne ke liye yeh factory constructor shamil karein
  factory InventoryItem.fromJson(Map<String, dynamic> json, String docId) {
    return InventoryItem(
      id: docId,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      totalQuantity: json['totalQuantity'] as int? ?? 0,
      supervisorId: json['supervisorId'] as String?,
      foremanId: json['foremanId'] as String?,
      itemId: '',
    );
  }
}
