import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foreman.dart';
import '../models/item_assignment.dart';
import '../services/app_data_service.dart';
import '../services/inventory_provider.dart';
import '../l10n/app_localizations.dart';

class SmartAddItemForm extends StatefulWidget {
  final ItemAssignment? existingAssignment;
  
  const SmartAddItemForm({
    super.key,
    this.existingAssignment,
  });

  @override
  State<SmartAddItemForm> createState() => _SmartAddItemFormState();
}

class _SmartAddItemFormState extends State<SmartAddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();

  String? _selectedForemanId;
  List<Foreman> _foremen = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    
    if (widget.existingAssignment != null) {
      _itemNameController.text = widget.existingAssignment!.itemName;
      _quantityController.text = widget.existingAssignment!.quantity.toString();
      _selectedForemanId = widget.existingAssignment!.foremanId;
    }
  }

  Future<void> _loadData() async {
    final service = Provider.of<AppDataService>(context, listen: false);
    await service.loadCurrentSupervisor();
    
    service.getForemenStream().listen((foremen) {
      if (mounted) {
        setState(() {
          _foremen = foremen;
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';
    final service = Provider.of<AppDataService>(context);
    final currentSupervisor = service.currentSupervisor;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0).copyWith(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Current Supervisor Info
              if (currentSupervisor != null)
                Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.person, color: Colors.blue),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic ? 'المشرف الحالي' : 'Current Supervisor',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                            Text(
                              isArabic 
                                  ? currentSupervisor.name_ar 
                                  : currentSupervisor.name_en,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Foreman Dropdown
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      value: _selectedForemanId,
                      hint: Text(isArabic ? 'اختر المراقب' : 'Select Foreman'),
                      decoration: InputDecoration(
                        labelText: isArabic ? 'المراقب' : 'Foreman',
                        border: const OutlineInputBorder(),
                      ),
                      items: _foremen.isEmpty
                          ? [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  isArabic 
                                      ? 'لا يوجد مراقبين متاحين' 
                                      : 'No foremen available',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              )
                            ]
                          : _foremen.map((foreman) {
                              return DropdownMenuItem<String>(
                                value: foreman.id,
                               child: Text(
  AppLocalizations.of(context)?.localeName == 'ar'
      ? foreman.name_ar
      : foreman.name_en,
),

                              );
                            }).toList(),
                      validator: (value) => value == null
                          ? (isArabic ? 'مطلوب' : 'Required')
                          : null,
                      onChanged: (value) => setState(() => _selectedForemanId = value),
                    ),
              const SizedBox(height: 16),

              // Item Name Field
              TextFormField(
                controller: _itemNameController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'اسم العنصر' : 'Item Name',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? (isArabic 
                          ? 'يرجى إدخال اسم العنصر' 
                          : 'Please enter item name')
                    : null,
              ),
              const SizedBox(height: 16),

              // Quantity Field
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'الكمية' : 'Quantity',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return isArabic
                        ? 'يرجى إدخال الكمية'
                        : 'Please enter quantity';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return isArabic
                        ? 'يرجى إدخال رقم صحيح'
                        : 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _submitForm,
                child: Text(
                  widget.existingAssignment != null
                      ? (isArabic ? 'تحديث' : 'Update')
                      : (isArabic ? 'حفظ' : 'Save'),
                ),
              ),

              // Delete Button (for existing assignments)
              if (widget.existingAssignment != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: _deleteItem,
                  child: Text(isArabic ? 'حذف' : 'Delete'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && 
        _selectedForemanId != null &&
        Provider.of<AppDataService>(context, listen: false).currentSupervisor != null) {
      
      final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
      final supervisorId = Provider.of<AppDataService>(context, listen: false)
          .currentSupervisor!.id;

      if (widget.existingAssignment != null) {
        // Update existing
        inventoryProvider.updateItemAssignment(
          widget.existingAssignment!.id,
          itemName: _itemNameController.text,
          quantity: int.parse(_quantityController.text),
          foremanId: _selectedForemanId!,
        );
      } else {
        // Create new
        inventoryProvider.assignNewItem(
          itemName: _itemNameController.text,
          quantity: int.parse(_quantityController.text),
          foremanId: _selectedForemanId!,
          supervisorId: supervisorId,
        );
      }
      Navigator.pop(context);
    }
  }

  void _deleteItem() {
    Provider.of<InventoryProvider>(context, listen: false)
        .deleteItemAssignment(widget.existingAssignment!.id);
    Navigator.pop(context);
  }
}