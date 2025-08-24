// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../services/app_data_service.dart';
// import '../services/inventory_provider.dart';
// import '../models/supervisor.dart';
// import '../models/foreman.dart';

// class AddItemForm extends StatefulWidget {
//   const AddItemForm({super.key});

//   @override
//   State<AddItemForm> createState() => _AddItemFormState();
// }

// class _AddItemFormState extends State<AddItemForm> {
//   final _formKey = GlobalKey<FormState>();
//   final _itemNameController = TextEditingController();
//   final _quantityController = TextEditingController();

//   Foreman? _selectedForeman;
//   Supervisor? _autoDetectedSupervisor;

//   @override
//   void dispose() {
//     _itemNameController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }

//   void _onForemanChanged(Foreman? newForeman) {
//     if (newForeman == null) return;

//     // Yahan asli magic hota hai!
//     // Hum AppDataService se supervisor dhoondenge
//     final appData = Provider.of<AppDataService>(context, listen: false);
//     // We need to get supervisors from stream, but for now we'll use a simple approach
//     // TODO: Fix this to use proper stream-based approach
//     final supervisor = Supervisor(
//       id: newForeman.supervisorId,
//       name_en: 'Supervisor (${newForeman.supervisorId})',
//       name_ar: 'مشرف (${newForeman.supervisorId})',
//       email: '',
//       role: 'supervisor',
//       areaId: '',
//     );

//     setState(() {
//       _selectedForeman = newForeman;
//       _autoDetectedSupervisor = supervisor;
//     });
//   }

//   Future<void> _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       if (_selectedForeman == null) {
//         // Agar foreman select nahi kiya to error dikhayein
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Please select a foreman')),
//         );
//         return;
//       }

//       final inventoryProvider = Provider.of<InventoryProvider>(
//         context,
//         listen: false,
//       );
//     try {
//   // Get the provider
//   final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
  
//   // Validate inputs
//   if (_itemNameController.text.isEmpty) {
//     throw 'Please enter an item name';
//   }
  
//   if (_quantityController.text.isEmpty) {
//     throw 'Please enter a quantity';
//   }
  
//   if (_selectedForeman == null) {
//     throw 'Please select a foreman';
//   }
  
//   if (_autoDetectedSupervisor == null) {
//     throw 'Supervisor not detected';
//   }

//   // Call the updated method
//   await inventoryProvider.assignItem(
//     itemName: _itemNameController.text.trim(),
//     quantity: int.tryParse(_quantityController.text) ?? 0,
//     foremanId: _selectedForeman!.id,
//     supervisorId: _autoDetectedSupervisor!.id,
//   );

//   // Show success message
//   ScaffoldMessenger.of(context).showSnackBar(
//     const SnackBar(content: Text('Item assigned successfully')),
//   );

//   // Clear the form
//   _itemNameController.clear();
//   _quantityController.clear();
//   setState(() {
//     _selectedForeman = null;
//   });
  
// } catch (e) {
//   // Show error message
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(content: Text(e.toString())),
//   );
// }

//       // Form submit hone ke baad form band kar dein
//       Navigator.of(context).pop();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Item Assigned Successfully!')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // AppDataService se foremen aur supervisors ki list hasil karein
//     final appData = Provider.of<AppDataService>(context, listen: false);

//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Assign New Item',
//               style: Theme.of(context).textTheme.headlineSmall,
//             ),
//             const SizedBox(height: 20),

//             // Item Name
//             TextFormField(
//               controller: _itemNameController,
//               decoration: const InputDecoration(
//                 labelText: 'Item Name',
//                 border: OutlineInputBorder(),
//               ),
//               validator: (value) => (value == null || value.isEmpty)
//                   ? 'Please enter item name'
//                   : null,
//             ),
//             const SizedBox(height: 16),

//             // Foreman Dropdown
//             StreamBuilder<List<Foreman>>(
//               stream: appData.getForemenStream(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const CircularProgressIndicator();
//                 }
//                 final foremen = snapshot.data!;
//                 return DropdownButtonFormField<Foreman?>(
//                   value: _selectedForeman,
//                   decoration: const InputDecoration(
//                     labelText: 'Select Foreman',
//                     border: OutlineInputBorder(),
//                   ),
//                   hint: const Text('Choose a foreman'),
//                   items: foremen.map((foreman) {
//                     return DropdownMenuItem<Foreman?>(
//                       value: foreman,
//                       child: Text(foreman.name),
//                     );
//                   }).toList(),
//                   onChanged: _onForemanChanged,
//                   validator: (value) =>
//                       (value == null) ? 'Please select a foreman' : null,
//                 );
//               },
//             ),
//             const SizedBox(height: 16),

//             // Auto-detected Supervisor (yeh field disabled rahegi)
//             TextFormField(
//               // Key ka istemal isliye taake supervisor change hone par field update ho
//               key: ValueKey(_autoDetectedSupervisor?.id),
//               initialValue:
//                   _autoDetectedSupervisor?.name_en ?? 'Supervisor (auto-selected)',
//               readOnly: true,
//               decoration: InputDecoration(
//                 labelText: 'Supervisor',
//                 border: const OutlineInputBorder(),
//                 filled: true,
//                 fillColor: Colors.grey[100],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Quantity
//             TextFormField(
//               controller: _quantityController,
//               decoration: const InputDecoration(
//                 labelText: 'Quantity',
//                 border: OutlineInputBorder(),
//               ),
//               keyboardType: TextInputType.number,
//               validator: (value) {
//                 if (value == null || value.isEmpty)
//                   return 'Please enter quantity';
//                 if (int.tryParse(value) == null || int.parse(value) <= 0) {
//                   return 'Please enter a valid quantity';
//                 }
//                 return null;
//               },
//             ),
//             const SizedBox(height: 24),

//             // Submit Button
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _submitForm,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 child: const Text(
//                   'Assign Item',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
