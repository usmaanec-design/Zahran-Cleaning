// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../services/inventory_provider.dart';

// class AddItemScreen extends StatefulWidget {
//   const AddItemScreen({super.key});

//   @override
//   State<AddItemScreen> createState() => _AddItemScreenState();
// }

// class _AddItemScreenState extends State<AddItemScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _quantityController = TextEditingController();
//   String _selectedCategory = 'Tools';

//   final List<String> _categories = [
//     'Tools',
//     'Chemicals',
//     'Equipment',
//     'Supplies',
//     'Safety Gear',
//   ];

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Add New Item'),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Item Name
//               TextFormField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'Item Name',
//                   hintText: 'e.g., Floor Cleaner - 5L',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.inventory),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter item name';
//                   }
//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // Category Dropdown
//               DropdownButtonFormField<String>(
//                 value: _selectedCategory,
//                 decoration: const InputDecoration(
//                   labelText: 'Category',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.category),
//                 ),
//                 items: _categories.map((category) {
//                   return DropdownMenuItem(
//                     value: category,
//                     child: Text(category),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedCategory = value!;
//                   });
//                 },
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please select a category';
//                   }
//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // Initial Quantity
//               TextFormField(
//                 controller: _quantityController,
//                 decoration: const InputDecoration(
//                   labelText: 'Initial Quantity',
//                   hintText: 'e.g., 50',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.numbers),
//                 ),
//                 keyboardType: TextInputType.number,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter initial quantity';
//                   }
//                   if (int.tryParse(value) == null) {
//                     return 'Please enter a valid number';
//                   }
//                   if (int.parse(value) <= 0) {
//                     return 'Quantity must be greater than 0';
//                   }
//                   return null;
//                 },
//               ),

//               const SizedBox(height: 32),

//               // Add Button
//               ElevatedButton.icon(
//                 onPressed: _addItem,
//                 icon: const Icon(Icons.add),
//                 label: const Text('Add Item'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   textStyle: const TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _addItem() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         final inventoryProvider = Provider.of<InventoryProvider>(
//           context,
//           listen: false,
//         );
//         final quantity = int.parse(_quantityController.text);

//       await inventoryProvider.addInventoryItem(
//   name: _nameController.text.trim(),
//   category: _selectedCategory,
//   quantity: quantity,
// );

//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Item added successfully!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: ${e.toString()}'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
// }
