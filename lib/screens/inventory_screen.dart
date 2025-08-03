import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/inventory_provider.dart';
import '../services/app_data_service.dart';
import '../models/item_assignment.dart';
import '../widgets/smart_add_item_form.dart';
import '../l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dono providers ko yahan access karein
    final inventoryProvider = Provider.of<InventoryProvider>(context);
    final appData = Provider.of<AppDataService>(
      context,
      listen: false,
    ); // listen: false zaroori hai

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.inventoryManagementTitle),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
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
                fillColor: Colors.grey.shade200,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // List of Assignments
          Expanded(
            child: Consumer<InventoryProvider>(
              builder: (context, inventoryProvider, child) {
                final assignments = inventoryProvider.itemAssignments;
                final filteredAssignments = assignments
                    .where(
                      (assignment) =>
                          assignment.itemName.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ) ||
                          _getForemanNameById(assignment.foremanId, appData)
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ||
                          _getSupervisorNameById(
                            assignment.supervisorId,
                            appData,
                          ).toLowerCase().contains(_searchQuery.toLowerCase()),
                    )
                    .toList();

                if (filteredAssignments.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No assignments found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add new assignments using the + button',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filteredAssignments.length,
                  itemBuilder: (context, index) {
                    final assignment = filteredAssignments[index];

                    // Hamara naya, khubsurat card yahan istemal hoga
                    return AssignmentCard(
                      assignment: assignment,
                      appData: appData, // AppDataService ko pass karein
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled:
                true, // Taake keyboard khulne par form oopar aa jaye
            builder: (ctx) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child:
                  const SmartAddItemForm(), // Hamara naya smart form yahan call hoga
            ),
          );
        },
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Helper functions to get names from IDs
  String _getSupervisorNameById(String id, AppDataService appData) {
    // This will be handled by StreamBuilder in the future
    return 'Loading...';
  }

  String _getForemanNameById(String id, AppDataService appData) {
    // This will be handled by StreamBuilder in the future
    return 'Loading...';
  }
}

// Yeh naya widget usi file mein class ke bahar paste karein
class AssignmentCard extends StatelessWidget {
  final ItemAssignment assignment;
  final AppDataService appData; // Hum AppDataService ko yahan pass karenge

  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.appData,
  });

  // Yeh helper function ID se naam dhoond kar dega
  String _getSupervisorNameById(String id) {
    // This will be handled by StreamBuilder in the future
    return 'Loading...';
  }

  String _getForemanNameById(String id) {
    // This will be handled by StreamBuilder in the future
    return 'Loading...';
  }

  @override
  Widget build(BuildContext context) {
    // ID se naam hasil karein
    final supervisorName = _getSupervisorNameById(assignment.supervisorId);
    final foremanName = _getForemanNameById(assignment.foremanId);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Item Name aur Quantity
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    assignment.itemName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    )!.quantityLabel(assignment.quantity.toString()),
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Middle Section: Supervisor aur Foreman ke naam
            Row(
              children: [
                // Supervisor Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.supervisorLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supervisorName, // <-- ID ki jagah NAAM
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),

                // Foreman Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.foremanLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        foremanName, // <-- ID ki jagah NAAM
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bottom Section: Date
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.assignedDateLabel(
                    DateFormat('dd MMM, yyyy').format(assignment.dateAssigned),
                  ),
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
