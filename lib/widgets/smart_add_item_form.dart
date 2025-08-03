// lib/widgets/smart_add_item_form.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foreman.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';
import '../services/inventory_provider.dart';
import '../l10n/app_localizations.dart';

class SmartAddItemForm extends StatefulWidget {
  const SmartAddItemForm({super.key});

  @override
  State<SmartAddItemForm> createState() => _SmartAddItemFormState();
}

class _SmartAddItemFormState extends State<SmartAddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();

  String? _selectedSupervisorId;
  String? _selectedForemanId;

  List<Foreman> _allForemen = [];
  List<Foreman> _filteredForemen = [];

  bool _isForemenLoading = true; // <-- Foremen ke liye alag loading state

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // Data load karne ke liye alag function
  Future<void> _loadInitialData() async {
    final service = Provider.of<AppDataService>(context, listen: false);

    // `.first` istemal karna kabhi kabhi masla karta hai, is liye hum `.listen` istemal karenge
    service.getForemenStream().listen((foremenList) {
      if (mounted) {
        // Yakeeni banayein ke widget abhi bhi screen par hai
        setState(() {
          _allForemen = foremenList;
          _isForemenLoading = false;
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
    final appData = Provider.of<AppDataService>(context, listen: false);
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(
          16.0,
        ).copyWith(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Supervisor Dropdown
              StreamBuilder<List<Supervisor>>(
                stream: appData.getSupervisorsStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final supervisors = snapshot.data!;

                  // **MASLE KA HAL #1: Yakeeni banayein ke selected ID list mein mojood hai**
                  if (_selectedSupervisorId != null &&
                      !supervisors.any((s) => s.id == _selectedSupervisorId)) {
                    _selectedSupervisorId = null;
                  }

                  return DropdownButtonFormField<String?>(
                    value: _selectedSupervisorId,
                    hint: Text(isArabic ? 'اختر المشرف' : 'Select Supervisor'),
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'المشرف' : 'Supervisor',
                      border: const OutlineInputBorder(),
                    ),
                    items: supervisors.map((s) {
                      return DropdownMenuItem<String?>(
                        value: s.id,
                        child: Text(isArabic ? s.name_ar : s.name_en),
                      );
                    }).toList(),
                    onChanged: (String? newSupervisorId) {
                      setState(() {
                        _selectedSupervisorId = newSupervisorId;
                        _selectedForemanId = null;
                        if (newSupervisorId != null) {
                          _filteredForemen = _allForemen
                              .where((f) => f.supervisorId == newSupervisorId)
                              .toList();
                        } else {
                          _filteredForemen = [];
                        }
                      });
                    },
                    validator: (value) => value == null
                        ? (isArabic ? 'مطلوب' : 'Required')
                        : null,
                  );
                },
              ),
              const SizedBox(height: 16),

              // Foreman Dropdown
              if (_selectedSupervisorId != null)
                _isForemenLoading
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String?>(
                        value: _selectedForemanId,
                        hint: Text(
                          isArabic ? 'اختر المراقب' : 'Select Foreman',
                        ),
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'المراقب' : 'Foreman',
                          border: const OutlineInputBorder(),
                        ),
                        // **MASLE KA HAL #2: Agar list khali ho to ek "disabled" item dikhayein**
                        items: _filteredForemen.isEmpty
                            ? [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(
                                    isArabic
                                        ? 'لا يوجد مراقبين لهذا المشرف'
                                        : 'No foremen for this supervisor',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ]
                            : _filteredForemen.map((foreman) {
                                return DropdownMenuItem<String?>(
                                  value: foreman.id,
                                  child: Text(
                                    foreman.name,
                                  ), // Using existing name property
                                );
                              }).toList(),
                        onChanged: (String? newForemanId) {
                          setState(() {
                            _selectedForemanId = newForemanId;
                          });
                        },
                        validator: (value) => value == null
                            ? (isArabic ? 'مطلوب' : 'Required')
                            : null,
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

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Provider.of<InventoryProvider>(
                      context,
                      listen: false,
                    ).assignNewItem(
                      itemName: _itemNameController.text,
                      quantity: int.parse(_quantityController.text),
                      foremanId: _selectedForemanId!,
                      supervisorId: _selectedSupervisorId!,
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text(isArabic ? 'تعيين العنصر' : 'Assign Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
