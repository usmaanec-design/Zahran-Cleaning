import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/item_assignment.dart';
import '../models/inventory_item.dart';
import '../models/assignment.dart';

class InventoryProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Local cache
  final List<ItemAssignment> _itemAssignments = [];
  List<ItemAssignment> get itemAssignments => _itemAssignments;

  final List<InventoryItem> _inventoryItems = [];
  List<InventoryItem> get inventoryItems => _inventoryItems;

  final Map<String, int> _usageData = {};

  /// Initialize the provider by loading data from Firestore
  Future<void> initialize() async {
    await _loadInventoryItems();
    await _loadItemAssignments();
  }

  Future<void> _loadInventoryItems() async {
    try {
      final snapshot = await _firestore.collection('inventoryItems').get();
      _inventoryItems.clear();
      for (var doc in snapshot.docs) {
        _inventoryItems.add(InventoryItem(
          id: doc.id,
          name: doc['name'] ?? '',
          category: doc['category'] ?? '',
          totalQuantity: (doc['totalQuantity'] ?? 0).toInt(),
          itemId: doc.id,
        ));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading inventory items: $e');
    }
  }

  // Future<void> _loadItemAssignments() async {
  //   try {
  //     final snapshot = await _firestore.collection('itemAssignments').get();
  //     _itemAssignments.clear();
  //     for (var doc in snapshot.docs) {
  //       _itemAssignments.add(ItemAssignment(
  //         id: doc.id,
  //         itemName: doc['itemName'] ?? '',
  //         quantity: (doc['quantity'] ?? 0).toInt(),
  //         foremanId: doc['foremanId'] ?? '',
  //         supervisorId: doc['supervisorId'] ?? '',
  //         dateAssigned: (doc['dateAssigned'] as Timestamp?)?.toDate() ?? DateTime.now(),
  //         itemId: doc.id,
  //       ));
  //     }
  //     notifyListeners();
  //   } catch (e) {
  //     debugPrint('Error loading item assignments: $e');
  //   }
  // }

  /// Add new inventory item to Firestore
  Future<void> addInventoryItem(
    String name, 
    String category, 
    int quantity,
  ) async {
    try {
      final docRef = _firestore.collection('inventoryItems').doc();
      
      final newItem = InventoryItem(
        id: docRef.id,
        name: name,
        category: category,
        totalQuantity: quantity,
        itemId: docRef.id,
      );

      await docRef.set({
        'id': docRef.id,
        'name': name,
        'category': category,
        'totalQuantity': quantity,
        'supervisorId': _auth.currentUser?.uid ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _inventoryItems.add(newItem);
      notifyListeners();
      debugPrint('✅ Inventory item added: $name');
    } catch (e) {
      debugPrint('Error adding inventory item: $e');
      rethrow;
    }
  }

  /// Add new item assignment and save to Firebase
  Future<void> assignNewItem({
    required String itemName,
    required int quantity,
    required String foremanId,
    required String supervisorId,
  }) async {
    try {
      final docRef = _firestore.collection('itemAssignments').doc();
      
      final newItem = ItemAssignment(
        id: docRef.id,
        itemName: itemName,
        quantity: quantity,
        foremanId: foremanId,
        supervisorId: supervisorId,
        dateAssigned: DateTime.now(),
        itemId: docRef.id,
      );

      await docRef.set({
        'id': docRef.id,
        'itemName': itemName,
        'quantity': quantity,
        'foremanId': foremanId,
        'supervisorId': supervisorId,
        'dateAssigned': FieldValue.serverTimestamp(),
      });

      _itemAssignments.add(newItem);
      notifyListeners();
      debugPrint('✅ Item assignment added: $itemName');
    } catch (e) {
      debugPrint('Error assigning item: $e');
      rethrow;
    }
  }

  /// Update assignment in Firestore
  Future<void> updateItemAssignment(
    String assignmentId, {
    required String itemName,
    required int quantity,
    required String foremanId,
  }) async {
    try {
      final index = _itemAssignments.indexWhere((a) => a.id == assignmentId);
      if (index != -1) {
        _itemAssignments[index] = _itemAssignments[index].copyWith(
          itemName: itemName,
          quantity: quantity,
          foremanId: foremanId,
        );

        await _firestore.collection('itemAssignments').doc(assignmentId).update({
          'itemName': itemName,
          'quantity': quantity,
          'foremanId': foremanId,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        notifyListeners();
        debugPrint('✏️ Assignment updated: $assignmentId');
      }
    } catch (e) {
      debugPrint('Error updating assignment: $e');
      rethrow;
    }
  }

  /// Delete assignment from Firestore
  Future<void> deleteItemAssignment(String assignmentId) async {
    try {
      await _firestore.collection('itemAssignments').doc(assignmentId).delete();
      _itemAssignments.removeWhere((a) => a.id == assignmentId);
      notifyListeners();
      debugPrint('🗑️ Assignment deleted: $assignmentId');
    } catch (e) {
      debugPrint('Error deleting assignment: $e');
      rethrow;
    }
  }

  // Helper methods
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
Future<void> _loadItemAssignments() async {
  try {
    debugPrint("🔥 Attempting to load from Firestore...");
    final snapshot = await _firestore.collection('itemAssignments').get();
    debugPrint("📦 Firestore returned ${snapshot.docs.length} documents");
    
    _itemAssignments.clear();
    for (var doc in snapshot.docs) {
      debugPrint("📄 Document ID: ${doc.id} | Data: ${doc.data()}");
      _itemAssignments.add(ItemAssignment(
        id: doc.id,
        itemName: doc['itemName'] ?? 'MISSING_NAME',
        quantity: (doc['quantity'] ?? 0).toInt(),
        supervisorId: doc['supervisorId'] ?? 'NULL_SUPERVISOR',
        foremanId: doc['foremanId'] ?? 'NULL_FOREMAN',
        dateAssigned: (doc['dateAssigned'] as Timestamp?)?.toDate() ?? DateTime.now(),
        itemId: doc.id, // Make sure this matches your model
      ));
    }
    notifyListeners();
  } catch (e, stackTrace) {
    debugPrint("❌ Firestore error: $e");
    debugPrint("Stack trace: $stackTrace");
    // Consider adding Crashlytics reporting here
  }
}
  String _getItemIdByName(String name) {
    return _inventoryItems.firstWhere((item) => item.name == name).id;
  }

  
}