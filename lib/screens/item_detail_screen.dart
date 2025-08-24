// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../services/inventory_provider.dart';
// import '../models/inventory_item.dart';
// import '../models/assignment.dart';

// class ItemDetailScreen extends StatefulWidget {
//   final InventoryItem item;

//   const ItemDetailScreen({super.key, required this.item});

//   @override
//   State<ItemDetailScreen> createState() => _ItemDetailScreenState();
// }

// class _ItemDetailScreenState extends State<ItemDetailScreen> {
//   String? selectedForemanId;
//   final TextEditingController _quantityController = TextEditingController();

//   @override
//   void dispose() {
//     _quantityController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.item.name),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//       ),
//       body: Consumer<InventoryProvider>(
//         builder: (context, inventoryProvider, child) {
//           final assignedQuantity = inventoryProvider.getAssignedQuantity(
//             widget.item.id,
//           );
//           final availableQuantity = inventoryProvider.getAvailableQuantity(
//             widget.item.id,
//           );
//           final assignments = inventoryProvider.getAssignmentsForItem(
//             widget.item.id,
//           );

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Item Details Card
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.item.name,
//                           style: const TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 6,
//                           ),
//                           decoration: BoxDecoration(
//                             color: _getCategoryColor(widget.item.category),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Text(
//                             widget.item.category,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Row(
//                           children: [
//                             _buildQuantityInfo(
//                               'Total in Stock',
//                               widget.item.totalQuantity,
//                               Colors.blue,
//                             ),
//                             const SizedBox(width: 16),
//                             _buildQuantityInfo(
//                               'Assigned',
//                               assignedQuantity,
//                               Colors.orange,
//                             ),
//                             const SizedBox(width: 16),
//                             _buildQuantityInfo(
//                               'Available',
//                               availableQuantity,
//                               Colors.green,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 24),

//                 // Action Buttons
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: availableQuantity > 0
//                             ? () =>
//                                   _showAssignDialog(context, inventoryProvider)
//                             : null,
//                         icon: const Icon(Icons.person_add),
//                         label: const Text('Assign to Foreman'),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.orange,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: assignments.isNotEmpty
//                             ? () => _showHistoryDialog(context, assignments)
//                             : null,
//                         icon: const Icon(Icons.history),
//                         label: const Text('View History'),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.grey[600],
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 24),

//                 // Assigned List
//                 if (assignments.isNotEmpty) ...[
//                   Text(
//                     'Current Assignments',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   ...assignments
//                       .where((a) => a.isActive)
//                       .map((assignment) => _buildAssignmentCard(assignment)),
//                 ],
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildQuantityInfo(String label, int quantity, Color color) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
//           const SizedBox(height: 4),
//           Text(
//             quantity.toString(),
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAssignmentCard(Assignment assignment) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Row(
//           children: [
//             const Icon(Icons.person, color: Colors.orange),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Foreman ID: ${assignment.foremanId}',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   Text(
//                     'Assigned: ${assignment.quantityAssigned} | Used: ${assignment.quantityUsed} | Remaining: ${assignment.remainingQuantity}',
//                     style: TextStyle(color: Colors.grey[600]),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showAssignDialog(
//     BuildContext context,
//     InventoryProvider inventoryProvider,
//   ) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Assign to Foreman'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             DropdownButtonFormField<String>(
//               value: selectedForemanId,
//               decoration: const InputDecoration(
//                 labelText: 'Select Foreman',
//                 border: OutlineInputBorder(),
//               ),
//               items: [
//                 const DropdownMenuItem(
//                   value: 'foreman1',
//                   child: Text('Foreman 1'),
//                 ),
//                 const DropdownMenuItem(
//                   value: 'foreman2',
//                   child: Text('Foreman 2'),
//                 ),
//                 const DropdownMenuItem(
//                   value: 'foreman3',
//                   child: Text('Foreman 3'),
//                 ),
//               ],
//               onChanged: (value) {
//                 setState(() {
//                   selectedForemanId = value;
//                 });
//               },
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: _quantityController,
//               decoration: const InputDecoration(
//                 labelText: 'Quantity',
//                 border: OutlineInputBorder(),
//               ),
//               keyboardType: TextInputType.number,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               if (selectedForemanId != null &&
//                   _quantityController.text.isNotEmpty) {
//                 try {
//                   final quantity = int.parse(_quantityController.text);
//                   inventoryProvider.assignItemToForeman(
//                     widget.item.id,
//                     selectedForemanId!,
//                     quantity,
//                   );
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('Item assigned successfully!'),
//                     ),
//                   );
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Error: ${e.toString()}')),
//                   );
//                 }
//               }
//             },
//             child: const Text('Assign'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showHistoryDialog(BuildContext context, List<Assignment> assignments) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Assignment History'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: assignments.length,
//             itemBuilder: (context, index) {
//               final assignment = assignments[index];
//               return ListTile(
//                 title: Text('Foreman: ${assignment.foremanId}'),
//                 subtitle: Text(
//                   'Assigned: ${assignment.quantityAssigned} | Used: ${assignment.quantityUsed} | Date: ${assignment.dateAssigned.toString().split(' ')[0]}',
//                 ),
//                 trailing: assignment.isActive
//                     ? const Icon(Icons.check_circle, color: Colors.green)
//                     : const Icon(Icons.cancel, color: Colors.red),
//               );
//             },
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getCategoryColor(String category) {
//     switch (category.toLowerCase()) {
//       case 'chemicals':
//         return Colors.red;
//       case 'tools':
//         return Colors.blue;
//       case 'equipment':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }
// }
