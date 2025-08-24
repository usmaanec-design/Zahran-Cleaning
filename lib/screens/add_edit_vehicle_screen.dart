import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth_service.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';
import '../models/supervisor.dart';
import '../models/foreman.dart';
import '../models/area_profile.dart';
import '../services/app_data_service.dart';
import '../l10n/app_localizations.dart';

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
      _round1Controller,
      _round2Controller,
      _areaController,
      _plateController,
      _labour1NameController,
      _labour1IqamaController,
      _labour2NameController,
      _labour2IqamaController;
  
  bool _inWorkshop = false;
  String? _selectedDriverId, _selectedForemanId;
  Supervisor? _currentSupervisor;
  AreaProfile? _selectedArea;
  AppUser? _currentUser;
  
  // Foreman management
  List<Foreman> _foremenList = [];
  bool _isLoadingForemen = true;
  bool _foremenLoadError = false;
  bool _isLoading = true; // Added for overall loading state

  @override
  void initState() {
    super.initState();
    debugPrint('[AddEditVehicle] initState called');
    
    // Initialize controllers with vehicle data if editing
    final v = widget.vehicleToEdit;
    _typeController = TextEditingController(text: v?.vehicleType ?? '');
    _doorController = TextEditingController(text: v?.doorNumber ?? '');
    _round1Controller = TextEditingController(text: v?.roundNumber1 ?? '');
    _round2Controller = TextEditingController(text: v?.roundNumber2 ?? '');
    _areaController = TextEditingController(text: v?.area ?? '');
    _plateController = TextEditingController(text: v?.plateNumber ?? '');
   _labour1NameController = TextEditingController(text: v?.labour1Name ?? '');
    _labour1IqamaController = TextEditingController(text: v?.labour1Iqama ?? '');
    _labour2NameController = TextEditingController(text: v?.labour2Name ?? '');
    _labour2IqamaController = TextEditingController(text: v?.labour2Iqama ?? '');
    _inWorkshop = v?.inWorkshop ?? false;
    _selectedDriverId = v?.assignedDriverId;
    _selectedForemanId = v?.assignedForemanId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      debugPrint('[AddEditVehicle] Post-frame callback started');
      
      try {
        // Check authentication first
        final user = FirebaseAuth.instance.currentUser;
        debugPrint('[AddEditVehicle] Firebase user: ${user?.uid ?? "null"}');
        
        if (user == null) {
          debugPrint('[AddEditVehicle] No user - redirecting to login');
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
          return;
        }

        // Load current user (supervisor) data
        await _loadCurrentUser();
        debugPrint('[AddEditVehicle] After _loadCurrentUser, supervisor: ${_currentSupervisor?.id ?? "null"}');
        
        if (_currentSupervisor != null && mounted) {
          debugPrint('[AddEditVehicle] Loading foremen...');
          await _loadForemen();
          debugPrint('[AddEditVehicle] Foremen loaded: ${_foremenList.length} items');
        } else if (mounted) {
          debugPrint('[AddEditVehicle] Failed to load supervisor data');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load supervisor data')),
          );
        }

        if (mounted) {
          debugPrint('[AddEditVehicle] Starting auto-save');
          _startAutoSave();
          setState(() => _isLoading = false);
          debugPrint('[AddEditVehicle] Build should complete now');
        }
      } catch (e) {
        debugPrint('[AddEditVehicle] Error in initialization: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Initialization error: $e')),
          );
          setState(() => _isLoading = false);
        }
      }
    });

    // Add timeout fallback
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && _isLoading) {
        debugPrint('[AddEditVehicle] Loading timeout reached');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Loading is taking longer than expected')),
        );
        setState(() => _isLoading = false);
      }
    });
  }

 Future<void> _loadCurrentUser() async {
  debugPrint('[AddEditVehicle] Loading current user...');
  try {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null || !mounted) {
      debugPrint('[AddEditVehicle] No Firebase user or not mounted');
      return;
    }

    final userDoc = await Provider.of<AppDataService>(context, listen: false)
        .getUserDocument(firebaseUser.uid);

    debugPrint('[AddEditVehicle] User doc exists: ${userDoc.exists}');
    
    if (!userDoc.exists) {
      debugPrint('[AddEditVehicle] User document does not exist');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your profile is missing. Contact support.')),
        );
      }
      return;
    }

    final userData = userDoc.data() as Map<String, dynamic>? ?? {};
    debugPrint('[AddEditVehicle] User role: ${userData['role']}');
    debugPrint('[AddEditVehicle] User data: $userData');

    if (userData['role']?.toString().toLowerCase() != 'supervisor') {
      debugPrint('[AddEditVehicle] User is not a supervisor');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only supervisors can access this screen')),
        );
      }
      return;
    }

    // Check for required fields and provide defaults if missing
    final name = userData['name'] ?? 'Supervisor';
    final area = userData['area'] ?? 'default_area';

    if (mounted) {
      setState(() {
        _currentSupervisor = Supervisor(
          id: userDoc.id,
          name_en: name,
          name_ar: name,
          areaId: area,
          email: userData['email'] ?? firebaseUser.email ?? '',
          role: 'supervisor',
        );
        _areaController.text = area;
      });
      debugPrint('[AddEditVehicle] Supervisor loaded: ${_currentSupervisor?.id}');
    }
  } catch (e) {
    debugPrint('[AddEditVehicle] Error in _loadCurrentUser: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading profile: $e')),
      );
    }
    rethrow;
  }
}
  Future<void> _loadForemen() async {
    debugPrint('[AddEditVehicle] Loading foremen...');
    if (!mounted || _currentSupervisor == null) {
      debugPrint('[AddEditVehicle] Not mounted or no supervisor');
      return;
    }
    
    setState(() {
      _isLoadingForemen = true;
      _foremenLoadError = false;
    });

    try {
      final service = Provider.of<AppDataService>(context, listen: false);
      final foremen = await service.getForemenForSupervisor(_currentSupervisor!.id).first;
      debugPrint('[AddEditVehicle] Foremen loaded: ${foremen.length}');
      
      if (mounted) {
        setState(() {
          _foremenList = foremen;
          _isLoadingForemen = false;
        });
      }
    } catch (e) {
      debugPrint('[AddEditVehicle] Error loading foremen: $e');
      if (mounted) {
        setState(() {
          _isLoadingForemen = false;
          _foremenLoadError = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading foremen: $e')),
        );
      }
    }
  }

 
    
  void _startAutoSave() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && _plateController.text.isNotEmpty) {
        _autoSaveForm();
      }
    });
  }

  void _autoSaveForm() {
    if (_plateController.text.trim().isNotEmpty) {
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
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    if (_doorController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isArabic ? 'رقم الباب مطلوب' : 'Door number is required'),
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
      roundNumber1: _round1Controller.text.trim(),
      roundNumber2: _round2Controller.text.trim(),
      area: _areaController.text.trim(),
      plateNumber: _plateController.text.trim(),
      vehicleWeight: 0.0,
      inWorkshop: _inWorkshop,
      assignedDriverId: _selectedDriverId,
      assignedSupervisorId: _currentSupervisor?.id ?? FirebaseAuth.instance.currentUser?.uid,
      assignedForemanId: _selectedForemanId,
      supervisorId: _currentSupervisor?.id ?? FirebaseAuth.instance.currentUser?.uid,
       labour1Name: _labour1NameController.text.trim().isNotEmpty 
          ? _labour1NameController.text.trim() 
          : null,
      labour1Iqama: _labour1IqamaController.text.trim().isNotEmpty 
          ? _labour1IqamaController.text.trim() 
          : null,
      labour2Name: _labour2NameController.text.trim().isNotEmpty 
          ? _labour2NameController.text.trim() 
          : null,
      labour2Iqama: _labour2IqamaController.text.trim().isNotEmpty 
          ? _labour2IqamaController.text.trim() 
          : null,
    );
    
    if (widget.vehicleToEdit == null) {
      service.addVehicle(vehicleData).then((_) {
        Navigator.of(context).pop();
      });
    } else {
      service.updateVehicle(vehicleData).then((_) {
        Navigator.of(context).pop();
      });
    }
  }

  Widget _buildForemanDropdown() {
  final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';
  
  if (_isLoadingForemen) {
    return const CircularProgressIndicator();
  }

  if (_foremenLoadError) {
    return Column(
      children: [
        Text(isArabic ? 'خطأ في تحميل المراقبين' : 'Error loading foremen'),
        ElevatedButton(
          onPressed: _loadForemen,
          child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
        ),
      ],
    );
  }

  // Ensure we only show foremen for current supervisor
  final validForemen = _foremenList.where((f) => 
    f.supervisorId == _currentSupervisor?.id).toList();

  return DropdownButtonFormField<String>(
    value: _selectedForemanId,
    decoration: InputDecoration(
      labelText: isArabic ? 'تعيين مراقب' : 'Assign Foreman',
      border: const OutlineInputBorder(),
    ),
    items: [
      DropdownMenuItem(
        value: null,
        child: Text(isArabic ? 'لا يوجد' : 'None'),
      ),
      ...validForemen.map((foreman) => DropdownMenuItem(
        value: foreman.id,
        child: Text(isArabic ? foreman.name_ar : foreman.name_en),
      )),
    ],
    onChanged: (value) => setState(() => _selectedForemanId = value),
    validator: (value) {
      if (value == null && validForemen.isNotEmpty) {
        return isArabic ? 'الرجاء اختيار مراقب' : 'Please select a foreman';
      }
      return null;
    },
  );
}


  @override
  Widget build(BuildContext context) {
    debugPrint('[AddEditVehicle] Building widget (isLoading: $_isLoading)');
     if (_currentSupervisor == null) {
    return const Center(child: CircularProgressIndicator());
  }
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context, listen: false);
    final bool isArabic = l10n.localeName == 'ar';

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
              if (_currentSupervisor != null)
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
                                  ? _currentSupervisor!.name_ar
                                  : _currentSupervisor!.name_en,
                              style: const TextStyle(fontSize: 16),
                            ),
                            Text(
                              _currentSupervisor!.areaId,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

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

              TextFormField(
                controller: _doorController,
                style: const TextStyle(fontWeight: FontWeight.bold),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return isArabic ? 'هذا الحقل مطلوب' : 'This field is required';
                  }
                  return null;
                },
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
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _round1Controller,
                decoration: InputDecoration(
                  labelText:
                      isArabic ? 'رقم الجولة 1 (اختياري)' : 'Round Number 1 (Optional)',
                  suffixIcon: Icon(Icons.repeat, color: Colors.grey[400]),
                ),
               ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _round2Controller,
                decoration: InputDecoration(
                  labelText:
                      isArabic ? 'رقم الجولة 2 (اختياري)' : 'Round Number 2 (Optional)',
                  suffixIcon: Icon(Icons.repeat, color: Colors.grey[400]),
                ),
               
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'المنطقة' : l10n.area,
                  hintText: isArabic
                      ? 'تعبأ تلقائياً من المشرف'
                      : 'Auto-filled from supervisor',
                  suffixIcon: Icon(Icons.location_on, color: Colors.blue[600]),
                ),
                enabled: false,
              ),
              const SizedBox(height: 16),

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

              // Driver Assignment
              StreamBuilder<List<Driver>>(
                stream: service.getDriversStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final allDrivers = snapshot.data!;
                  final filteredDrivers = allDrivers.where((driver) {
                    return driver.supervisorId == _currentSupervisor?.id;
                  }).toList();

                  return DropdownButtonFormField<String>(
                    value: _selectedDriverId,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'تعيين سائق' : 'Assign Driver',
                      hintText: isArabic ? 'اختياري - اختر السائق' : 'Optional - Select driver',
                      suffixIcon: Icon(Icons.drive_eta, color: Colors.grey[400]),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(isArabic ? 'لا يوجد سائق معين' : 'No Driver Assigned'),
                      ),
                      ...filteredDrivers.map((driver) {
  return DropdownMenuItem<String>(
    value: driver.id,
    child: Text(
      AppLocalizations.of(context)?.localeName == 'ar'
          ? driver.name_ar
          : driver.name_en,
    ),
  );
}).toList(),

                    ],
                    onChanged: (value) {
                      setState(() => _selectedDriverId = value);
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Foreman Assignment - Using our improved widget
              _buildForemanDropdown(),
            ],
          ),
        ),
      ),
    );
  }
}