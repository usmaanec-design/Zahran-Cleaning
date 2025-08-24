// lib/services/inventory_provider.dart

import 'package:flutter/material.dart';
import 'dart:math';
import '../models/item_assignment.dart';
import '../models/inventory_item.dart';
import '../models/assignment.dart';

class InventoryProvider with ChangeNotifier {
  // Item assignments
  final List<ItemAssignment> _itemAssignments = [];
  List<ItemAssignment> get itemAssignments => _itemAssignments;

  // Inventory items
  final List<InventoryItem> _inventoryItems = [];
  List<InventoryItem> get inventoryItems => _inventoryItems;

  // Usage data per assignment ID
  final Map<String, int> _usageData = {}; // assignmentId -> usedQuantity

  void assignNewItem({
    required String itemName,
    required int quantity,
    required String foremanId,
    required String supervisorId,
  }) {
    final newItem = ItemAssignment(
      id: Random().nextDouble().toString(),
      itemName: itemName,
      quantity: quantity,
      foremanId: foremanId,
      supervisorId: supervisorId,
      dateAssigned: DateTime.now(), itemId: '',
    );

    _itemAssignments.add(newItem);
    print(
      'Naya Item Assign Hua: ${newItem.itemName}, Foreman ID: ${newItem.foremanId}, Supervisor ID: ${newItem.supervisorId}',
    );
    notifyListeners();
  }

  void addInventoryItem(String name, String category, int quantity) {
    final newItem = InventoryItem(
      id: Random().nextDouble().toString(),
      name: name,
      category: category,
      totalQuantity: quantity,
      itemId: '',
    );

    _inventoryItems.add(newItem);
    print(
      'Inventory Item Added: ${newItem.name}, Quantity: ${newItem.totalQuantity}',
    );
    notifyListeners();
  }

  int getAssignedQuantity(String itemId) {
    return _itemAssignments
        .where((a) => _getItemIdByName(a.itemName) == itemId)
        .fold(0, (sum, a) => sum + a.quantity);
  }

  int getAvailableQuantity(String itemId) {
    final item = _inventoryItems.firstWhere((item) => item.id == itemId);
    final assignedQty = getAssignedQuantity(itemId);
    return item.totalQuantity - assignedQty;
  }

  List<Assignment> getAssignmentsForItem(String itemId) {
    return _itemAssignments
        .where((a) => _getItemIdByName(a.itemName) == itemId)
        .map((a) {
          final usedQty = _usageData[a.id] ?? 0;
          return Assignment(
            id: a.id,
            itemId: itemId,
            foremanId: a.foremanId,
            quantityAssigned: a.quantity,
            quantityUsed: usedQty,
            dateAssigned: a.dateAssigned,
          );
        })
        .toList();
  }

  List<Assignment> getInventoryForForeman(String foremanId) {
    return _itemAssignments.where((a) => a.foremanId == foremanId).map((a) {
      final usedQty = _usageData[a.id] ?? 0;
      final itemId = _getItemIdByName(a.itemName);
      return Assignment(
        id: a.id,
        itemId: itemId,
        foremanId: a.foremanId,
        quantityAssigned: a.quantity,
        quantityUsed: usedQty,
        dateAssigned: a.dateAssigned,
      );
    }).toList();
  }

  void reportUsage(String assignmentId, int quantityUsed) {
    final currentUsed = _usageData[assignmentId] ?? 0;
    _usageData[assignmentId] = currentUsed + quantityUsed;
    notifyListeners();
  }

  // Helper to get item ID by name
  String _getItemIdByName(String name) {
    return _inventoryItems.firstWhere((item) => item.name == name).id;
  }

  void assignItemToForeman(String itemId, String foremanId, int quantity) {
    final item = _inventoryItems.firstWhere((item) => item.id == itemId);
    assignNewItem(
      itemName: item.name,
      quantity: quantity,
      foremanId: foremanId,
      supervisorId: item.supervisorId ?? 'defaultSupervisor',
    );
  }
}
