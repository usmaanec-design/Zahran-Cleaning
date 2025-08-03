import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/foreman.dart';
import '../models/supervisor.dart';
import '../models/area_profile.dart';
import '../services/app_data_service.dart';

class AddEditForemanScreen extends StatefulWidget {
  final Foreman? foremanToEdit;
  const AddEditForemanScreen({super.key, this.foremanToEdit});

  @override
  State<AddEditForemanScreen> createState() => _AddEditForemanScreenState();
}

class _AddEditForemanScreenState extends State<AddEditForemanScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController,
      _areaController,
      _phoneController,
      _roundNumberController,
      _totalAssignedLabourController;
  String? _selectedSupervisorId;
  Supervisor? _selectedSupervisor;

  @override
  void initState() {
    super.initState();
    final f = widget.foremanToEdit;
    _nameController = TextEditingController(text: f?.name ?? '');
    _areaController = TextEditingController(text: ''); // Not in Foreman model
    _phoneController = TextEditingController(text: ''); // Not in Foreman model
    _roundNumberController = TextEditingController(text: f?.roundNumber ?? '');
    _totalAssignedLabourController = TextEditingController(
      text: f?.totalAssignedLabour.toString() ?? '',
    );
    _selectedSupervisorId = f?.supervisorId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _phoneController.dispose();
    _roundNumberController.dispose();
    _totalAssignedLabourController.dispose();
    super.dispose();
  }

  void _saveForm() {
    // Only validate essential fields
    if (_nameController.text.trim().isNotEmpty) {
      final service = context.read<AppDataService>();
      final foremanData = Foreman(
        id: widget.foremanToEdit?.id ?? DateTime.now().toString(),
        name: _nameController.text.trim(),
        roundNumber: _roundNumberController.text.trim(),
        supervisorId: _selectedSupervisorId ?? '', // Optional now
        totalAssignedLabour:
            int.tryParse(_totalAssignedLabourController.text) ?? 0,
      );

      if (widget.foremanToEdit == null) {
        service.addForeman(foremanData);
      } else {
        service.updateForeman(foremanData);
      }
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter foreman name')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context, listen: false);
    // Language check for display
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.foremanToEdit == null
              ? (isArabic ? 'إضافة مراقب' : 'Add Foreman')
              : (isArabic ? 'تعديل المراقب' : 'Edit Foreman'),
        ),
        actions: [
          IconButton(onPressed: _saveForm, icon: const Icon(Icons.save)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.foremanName),
                validator: (value) =>
                    value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              // Smart Area Selection - Auto-filled based on supervisor selection
              TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  labelText: l10n.area,
                  hintText: 'Auto-filled when supervisor is selected',
                  suffixIcon: Icon(Icons.location_on, color: Colors.blue[600]),
                ),
                enabled: false, // Disabled to prevent manual editing
                // No validator - optional field
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                // No validator - optional field
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roundNumberController,
                decoration: InputDecoration(labelText: l10n.roundNumber),
                // No validator - optional field
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalAssignedLabourController,
                decoration: InputDecoration(
                  labelText: l10n.totalAssignedLabour,
                ),
                keyboardType: TextInputType.number,
                // No validator - optional field
              ),
              const SizedBox(height: 20),
              Text(
                l10n.assignment,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Supervisor>>(
                stream: service.getSupervisorsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData) {
                    return const Text('No supervisors available');
                  }

                  final supervisors = snapshot.data!;
                  return DropdownButtonFormField<String>(
                    value: _selectedSupervisorId,
                    decoration: InputDecoration(
                      labelText: l10n.assignSupervisor,
                      border: const OutlineInputBorder(),
                    ),
                    items: supervisors.map((supervisor) {
                      return DropdownMenuItem(
                        value: supervisor.id,
                        child: Text(
                          // Language-aware display
                          isArabic ? supervisor.name_ar : supervisor.name_en,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSupervisorId = value;
                        // Find selected supervisor and auto-fill area
                        if (value != null) {
                          _selectedSupervisor = supervisors.firstWhere(
                            (s) => s.id == value,
                          );
                          // Get area name from areaId - we'll implement this later
                          _areaController.text = _selectedSupervisor!.areaId;
                        } else {
                          _selectedSupervisor = null;
                          _areaController.clear();
                        }
                      });
                    },
                    // No validator - optional field
                  );
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    widget.foremanToEdit == null
                        ? (isArabic ? 'إضافة مراقب' : 'Add Foreman')
                        : (isArabic ? 'حفظ' : 'Save'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
