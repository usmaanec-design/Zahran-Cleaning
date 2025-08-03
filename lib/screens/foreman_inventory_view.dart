import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/inventory_provider.dart';
import '../models/assignment.dart';
import '../models/inventory_item.dart';

class ForemanInventoryView extends StatefulWidget {
  final String foremanId;

  const ForemanInventoryView({super.key, required this.foremanId});

  @override
  State<ForemanInventoryView> createState() => _ForemanInventoryViewState();
}

class _ForemanInventoryViewState extends State<ForemanInventoryView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Inventory - ${widget.foremanId}'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          final assignments = inventoryProvider.getInventoryForForeman(
            widget.foremanId,
          );

          if (assignments.isEmpty) {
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
                    'No items assigned to you yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Contact your supervisor to get items assigned',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              final item = inventoryProvider.items.firstWhere(
                (item) => item.id == assignment.itemId,
                orElse: () => InventoryItem(
                  id: 'unknown',
                  name: 'Unknown Item',
                  category: 'Unknown',
                  totalQuantity: 0,
                ),
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(item.category),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.category,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Quantity Information
                      Row(
                        children: [
                          _buildQuantityInfo(
                            'Assigned',
                            assignment.quantityAssigned,
                            Colors.blue,
                          ),
                          const SizedBox(width: 16),
                          _buildQuantityInfo(
                            'Used',
                            assignment.quantityUsed,
                            Colors.red,
                          ),
                          const SizedBox(width: 16),
                          _buildQuantityInfo(
                            'Remaining',
                            assignment.remainingQuantity,
                            Colors.green,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Report Usage Button
                      if (assignment.remainingQuantity > 0)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _showUsageDialog(context, assignment),
                            icon: const Icon(Icons.report),
                            label: const Text('Report Usage'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildQuantityInfo(String label, int quantity, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            quantity.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showUsageDialog(BuildContext context, Assignment assignment) {
    final TextEditingController usageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Usage'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'How many items did you use?',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: usageController,
              decoration: InputDecoration(
                labelText: 'Quantity Used',
                hintText:
                    'Enter quantity (max: ${assignment.remainingQuantity})',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (usageController.text.isNotEmpty) {
                try {
                  final quantityUsed = int.parse(usageController.text);
                  if (quantityUsed <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Quantity must be greater than 0'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  if (quantityUsed > assignment.remainingQuantity) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Cannot use more than ${assignment.remainingQuantity} items',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final inventoryProvider = Provider.of<InventoryProvider>(
                    context,
                    listen: false,
                  );
                  inventoryProvider.reportUsage(assignment.id, quantityUsed);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Usage reported: $quantityUsed items'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'chemicals':
        return Colors.red;
      case 'tools':
        return Colors.blue;
      case 'equipment':
        return Colors.green;
      case 'supplies':
        return Colors.purple;
      case 'safety gear':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
