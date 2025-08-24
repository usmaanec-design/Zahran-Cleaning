import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/models/foreman.dart';
import '../models/item_assignment.dart';
import '../services/app_data_service.dart';
import '../services/inventory_provider.dart';
import '../widgets/smart_add_item_form.dart';
import '../l10n/app_localizations.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }


  Future<void> _initializeData() async {
    try {
      final appData = Provider.of<AppDataService>(context, listen: false);
      await appData.loadCurrentSupervisor();
      
      final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
      await inventoryProvider.initialize();
      
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: ${e.toString()}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context);
    final currentSupervisor = appData.currentSupervisor;
    final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.inventoryManagementTitle),
        actions: [
          if (currentSupervisor != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  isArabic ? currentSupervisor.name_ar : currentSupervisor.name_en,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchAssignmentsHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Assignments List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Consumer<InventoryProvider>(
                    builder: (context, inventoryProvider, child) {
                      final assignments = _filterAssignments(
                        inventoryProvider.itemAssignments,
                        currentSupervisor?.id ?? '',
                      );

                      if (assignments.isEmpty) {
                        return _buildEmptyState(isArabic);
                      }

                      return RefreshIndicator(
                        onRefresh: _initializeData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: assignments.length,
                          itemBuilder: (context, index) {
                            return AssignmentCard(
                              assignment: assignments[index],
                              onEdit: () => _showEditForm(context, assignments[index]),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<ItemAssignment> _filterAssignments(
    List<ItemAssignment> allAssignments,
    String supervisorId,
  ) {
    return allAssignments
        .where((a) => a.supervisorId == supervisorId)
        .where((a) => 
            a.itemName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            a.foremanId.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'لا توجد عناصر مسجلة' : 'No items found',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showAddForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const SmartAddItemForm(),
    );
  }

  void _showEditForm(BuildContext context, ItemAssignment assignment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SmartAddItemForm(existingAssignment: assignment),
    );
  }
}

class AssignmentCard extends StatelessWidget {
  final ItemAssignment assignment;
  final VoidCallback onEdit;

  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    Future<Foreman?> getForemanById(String id) async {
  final doc = await FirebaseFirestore.instance.collection('foremen').doc(id).get();
  if (doc.exists) {
    return Foreman.fromFirestore(doc);
  }
  return null;
}

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  assignment.itemName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: onEdit,
                ),
              ],
            ),
            const SizedBox(height: 8),

// ✅ Show Quantity
Text('Quantity: ${assignment.quantity}'),

const SizedBox(height: 8),

// ✅ Show Foreman Name
FutureBuilder<Foreman?>(
  
  future: getForemanById(assignment.foremanId),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return const Text('Loading...');
    final foreman = snapshot.data!;
    return Text(
      'Foreman: ${AppLocalizations.of(context)?.localeName == 'ar'
          ? foreman.name_ar
          : foreman.name_en}',
    );
  },
),

const SizedBox(height: 8),

// ✅ Show Assigned Date
Text(
  'Assigned: ${DateFormat('MMM dd, yyyy').format(assignment.dateAssigned)}',
  style: TextStyle(color: Colors.grey[600]),
),

          ],
        ),
      ),
    );
  }
}