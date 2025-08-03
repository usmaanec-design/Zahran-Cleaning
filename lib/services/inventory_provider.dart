import 'package:flutter/material.dart';
import '../models/item_assignment.dart'; // Humara naya model
import 'dart:math';

class InventoryProvider with ChangeNotifier {
  // Is provider ka kaam sirf assignments ka record rakhna hai.
  // Asal data (Supervisors, Foremen) AppDataService se aega.

  final List<ItemAssignment> _itemAssignments = [];
  List<ItemAssignment> get itemAssignments => _itemAssignments;

  // Form se data le kar naya assignment banane ka function
  void assignNewItem({
    required String itemName,
    required int quantity,
    required String foremanId,
    required String supervisorId,
  }) {
    final newItem = ItemAssignment(
      id: Random().nextDouble().toString(), // Ek temporary unique ID
      itemName: itemName,
      quantity: quantity,
      foremanId: foremanId,
      supervisorId: supervisorId,
      dateAssigned: DateTime.now(),
    );

    _itemAssignments.add(newItem);

    // Debug ke liye print statement
    print(
      'Naya Item Assign Hua: ${newItem.itemName}, Foreman ID: ${newItem.foremanId}, Supervisor ID: ${newItem.supervisorId}',
    );

    notifyListeners();
  }
}
