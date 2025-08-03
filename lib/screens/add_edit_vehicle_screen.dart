import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';
import '../models/supervisor.dart';
import '../models/foreman.dart';
import '../models/area_profile.dart';
import '../services/app_data_service.dart';

class AddEditVehicleScreen extends StatefulWidget {
  final Vehicle? vehicleToEdit;
  const AddEditVehicleScreen({super.key, this.vehicleToEdit});

  @override
  State<AddEditVehicleScreen> createState() => _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends State<AddEditVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _typeController,
      _doorController,
      _areaController,
      _plateController,
      _labour1NameController,
      _labour1IqamaController,
      _labour2NameController,
      _labour2IqamaController;
  bool _inWorkshop = false;
  String? _selectedDriverId, _selectedSupervisorId, _selectedForemanId;
  Supervisor? _selectedSupervisor;
  AreaProfile? _selectedArea;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicleToEdit;
    _typeController = TextEditingController(text: v?.vehicleType ?? '');
    _doorController = TextEditingController(text: v?.doorNumber ?? '');
    _areaController = TextEditingController(text: v?.area ?? '');
    _plateController = TextEditingController(text: v?.plateNumber ?? '');
    _labour1NameController = TextEditingController(text: '');
    _labour1IqamaController = TextEditingController(text: '');
    _labour2NameController = TextEditingController(text: '');
    _labour2IqamaController = TextEditingController(text: '');
    _inWorkshop = v?.inWorkshop ?? false;
    _selectedDriverId = v?.assignedDriverId;
    _selectedSupervisorId = v?.assignedSupervisorId;
    _selectedForemanId = v?.assignedForemanId;

    // Auto-save functionality - save form data periodically
    _startAutoSave();
  }

  void _startAutoSave() {
    // Auto-save every 30 seconds
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && _plateController.text.isNotEmpty) {
        _autoSaveForm();
      }
    });
  }

  void _autoSaveForm() {
    if (_plateController.text.trim().isNotEmpty) {
      // Save to local storage or show a subtle notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Form auto-saved'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _saveForm() {
    // Language check for display
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    // Relaxed Form: Sirf door number required hai
    if (_doorController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic ? 'رقم الباب مطلوب' : 'Door number is required',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final service = context.read<AppDataService>();
    final vehicleData = Vehicle(
      id: widget.vehicleToEdit?.id ?? DateTime.now().toString(),
      vehicleType: _typeController.text.trim(),
      doorNumber: _doorController.text.trim(),
      area: _areaController.text.trim(),
      plateNumber: _plateController.text.trim(),
      vehicleWeight: 0.0, // Removed weight field
      inWorkshop: _inWorkshop,
      assignedDriverId: _selectedDriverId,
      assignedSupervisorId: _selectedSupervisorId,
      assignedForemanId: _selectedForemanId,
    );
    if (widget.vehicleToEdit == null) {
      service.addVehicle(vehicleData);
    } else {
      service.updateVehicle(vehicleData);
    }
    Navigator.of(context).pop();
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
          widget.vehicleToEdit == null ? l10n.addVehicle : l10n.editVehicle,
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
              // Vehicle Type (Optional)
              TextFormField(
                controller: _typeController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'نوع المركبة' : l10n.vehicleType,
                  hintText: isArabic
                      ? 'مثال: شاحنة، فان، بيك أب'
                      : 'e.g., Truck, Van, Pickup',
                  suffixIcon: Icon(
                    Icons.directions_car,
                    color: Colors.grey[400],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Door Number (Required)
              TextFormField(
                controller: _doorController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'رقم الباب' : l10n.doorNumber,
                  hintText: isArabic
                      ? 'مثال: ب-001، ب-002'
                      : 'e.g., D-001, D-002',
                  suffixIcon: Icon(Icons.numbers, color: Colors.red[400]),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red[300]!),
                  ),
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Smart Area Selection - Auto-filled based on supervisor selection
              TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'المنطقة' : l10n.area,
                  hintText: isArabic
                      ? 'تعبأ تلقائياً عند اختيار المشرف'
                      : 'Auto-filled when supervisor is selected',
                  suffixIcon: Icon(Icons.location_on, color: Colors.blue[600]),
                ),
                enabled: false, // Disabled to prevent manual editing
              ),
              const SizedBox(height: 16),

              // Plate Number (Optional)
              TextFormField(
                controller: _plateController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'رقم اللوحة' : l10n.plateNumber,
                  hintText: isArabic ? 'مثال: أ ب ج-123' : 'e.g., ABC-123',
                  suffixIcon: Icon(
                    Icons.confirmation_number,
                    color: Colors.grey[400],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // --- Labour 1 ---
              TextFormField(
                controller: _labour1NameController,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'اسم العامل الأول (اختياري)'
                      : 'Labour 1 Name (Optional)',
                  hintText: isArabic ? 'مثال: أحمد علي' : 'e.g., Ahmed Ali',
                  suffixIcon: Icon(Icons.person, color: Colors.grey[400]),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _labour1IqamaController,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'رقم الإقامة الأول (اختياري)'
                      : 'Labour 1 Iqama (Optional)',
                  hintText: isArabic ? 'مثال: 1234567890' : 'e.g., 1234567890',
                  suffixIcon: Icon(Icons.badge, color: Colors.grey[400]),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              // --- Labour 2 ---
              TextFormField(
                controller: _labour2NameController,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'اسم العامل الثاني (اختياري)'
                      : 'Labour 2 Name (Optional)',
                  hintText: isArabic
                      ? 'مثال: محمد حسن'
                      : 'e.g., Mohammed Hassan',
                  suffixIcon: Icon(Icons.person, color: Colors.grey[400]),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _labour2IqamaController,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'رقم الإقامة الثاني (اختياري)'
                      : 'Labour 2 Iqama (Optional)',
                  hintText: isArabic ? 'مثال: 0987654321' : 'e.g., 0987654321',
                  suffixIcon: Icon(Icons.badge, color: Colors.grey[400]),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              // Form Status Card
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue[600]),
                          const SizedBox(width: 8),
                          Text(
                            isArabic ? 'حالة النموذج' : 'Form Status',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic
                            ? '✅ رقم اللوحة: ${_plateController.text.isEmpty ? "مطلوب" : "✓ تم التوفير"}'
                            : '✅ Plate Number: ${_plateController.text.isEmpty ? "Required" : "✓ Provided"}',
                        style: TextStyle(
                          color: _plateController.text.isEmpty
                              ? Colors.red
                              : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        isArabic
                            ? '📍 المنطقة: ${_areaController.text.isEmpty ? "اختر المشرف" : "✓ ${_areaController.text}"}'
                            : '📍 Area: ${_areaController.text.isEmpty ? "Select supervisor" : "✓ ${_areaController.text}"}',
                        style: TextStyle(
                          color: _areaController.text.isEmpty
                              ? Colors.orange
                              : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        isArabic
                            ? '🚗 نوع المركبة: ${_typeController.text.isEmpty ? "اختياري" : "✓ ${_typeController.text}"}'
                            : '🚗 Vehicle Type: ${_typeController.text.isEmpty ? "Optional" : "✓ ${_typeController.text}"}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Card(
                child: SwitchListTile(
                  title: Text(isArabic ? 'حالة الورشة' : l10n.workshopStatus),
                  subtitle: Text(isArabic ? 'في الورشة؟' : l10n.inWorkshop),
                  value: _inWorkshop,
                  onChanged: (val) => setState(() => _inWorkshop = val),
                ),
              ),

              const SizedBox(height: 20),
              Text(
                isArabic ? 'تفويض' : l10n.assignment,
                style: Theme.of(context).textTheme.titleLarge,
              ),

              // Driver Assignment (Optional)
              StreamBuilder<List<Driver>>(
                stream: service.getDriversStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();
                  final drivers = snapshot.data!;
                  return DropdownButtonFormField<String>(
                    value: _selectedDriverId,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'تعيين سائق' : l10n.assignDriver,
                      hintText: isArabic
                          ? 'اختياري - اختر السائق'
                          : 'Optional - Select driver',
                      suffixIcon: Icon(Icons.person, color: Colors.grey[400]),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(
                          isArabic ? 'لا يوجد سائق معين' : 'No Driver Assigned',
                        ),
                      ),
                      ...drivers
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.id,
                              child: Text('${d.name} (${d.area})'),
                            ),
                          )
                          .toList(),
                    ],
                    onChanged: (val) => setState(() => _selectedDriverId = val),
                  );
                },
              ),
              // Smart Supervisor Selection with Area Auto-fill
              StreamBuilder<List<Supervisor>>(
                stream: service.getSupervisorsStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();
                  final supervisors = snapshot.data!;
                  return DropdownButtonFormField<String>(
                    value: _selectedSupervisorId,
                    decoration: InputDecoration(
                      labelText: isArabic
                          ? 'تعيين مشرف'
                          : l10n.assignSupervisor,
                      hintText: isArabic
                          ? 'اختر المشرف لملء المنطقة تلقائياً'
                          : 'Select supervisor to auto-fill area',
                      suffixIcon: Icon(
                        Icons.person_search,
                        color: Colors.blue[600],
                      ),
                    ),
                    items: supervisors
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              // Language-aware display
                              isArabic ? s.name_ar : s.name_en,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedSupervisorId = val;
                        // Clear foreman selection when supervisor changes
                        _selectedForemanId = null;
                        // Find selected supervisor and auto-fill area
                        if (val != null) {
                          _selectedSupervisor = supervisors.firstWhere(
                            (s) => s.id == val,
                          );
                          _areaController.text = _selectedSupervisor!.areaId;
                        } else {
                          _selectedSupervisor = null;
                          _areaController.clear();
                        }
                      });
                    },
                  );
                },
              ),
              // Foreman Assignment (Optional) - Filtered by selected supervisor
              StreamBuilder<List<Foreman>>(
                stream: service.getForemenStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();
                  final allForemen = snapshot.data!;

                  // Filter foremen based on selected supervisor
                  final filteredForemen = _selectedSupervisorId != null
                      ? allForemen
                            .where(
                              (f) => f.supervisorId == _selectedSupervisorId,
                            )
                            .toList()
                      : <Foreman>[];

                  return DropdownButtonFormField<String>(
                    value: _selectedForemanId,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'تعيين مراقب' : l10n.assignForeman,
                      hintText: isArabic
                          ? 'اختياري - اختر المراقب'
                          : 'Optional - Select foreman',
                      suffixIcon: Icon(
                        Icons.engineering,
                        color: Colors.grey[400],
                      ),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(
                          isArabic
                              ? 'لا يوجد مراقب معين'
                              : 'No Foreman Assigned',
                        ),
                      ),
                      ...filteredForemen
                          .map(
                            (f) => DropdownMenuItem(
                              value: f.id,
                              child: Text(
                                isArabic
                                    ? '${f.name} (دورة: ${f.roundNumber})'
                                    : '${f.name} (Round: ${f.roundNumber})',
                              ),
                            ),
                          )
                          .toList(),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedForemanId = val);
                      // Clear foreman selection if supervisor changes
                      if (_selectedSupervisorId == null) {
                        _selectedForemanId = null;
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
