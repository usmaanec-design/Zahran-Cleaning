import 'package:flutter/material.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import '../models/driver.dart';
import '../models/vehicle.dart';
import '../services/app_data_service.dart';
import '../models/supervisor.dart';
import '../models/foreman.dart';

class ManageFleetScreen extends StatefulWidget {
  final bool isArabic;
  const ManageFleetScreen({super.key, required this.isArabic});

  @override
  State<ManageFleetScreen> createState() => _ManageFleetScreenState();
}

class _ManageFleetScreenState extends State<ManageFleetScreen> {
  final AppDataService _dataService = AppDataService();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isArabic ? 'إدارة الأسطول' : 'Manage Fleet'),
          bottom: TabBar(
            tabs: [
              Tab(text: widget.isArabic ? 'السائقين' : 'Drivers'),
              Tab(text: widget.isArabic ? 'المركبات' : 'Vehicles'),
            ],
          ),
        ),
        body: TabBarView(children: [_buildDriversTab(), _buildVehiclesTab()]),
      ),
    );
  }

  Widget _buildDriversTab() {
    return StreamBuilder<List<Driver>>(
      stream: _dataService.getDriversStream(),
      builder: (context, snapshot) {
        final drivers = snapshot.data ?? [];
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: drivers.length,
                itemBuilder: (context, index) {
                  final driver = drivers[index];
                  return ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(
                      widget.isArabic ? driver.name_ar : driver.name_en,
                    ),
                    subtitle: Text(
                      '${widget.isArabic ? 'رقم الإقامة' : 'Iqama'}: ${driver.iqamaNumber}\n${widget.isArabic ? 'الرقم الوظيفي' : 'ID'}: ${driver.id}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showDriverForm(driver: driver),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteDriver(driver.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: FloatingActionButton.extended(
                onPressed: () => _showDriverForm(),
                icon: const Icon(Icons.add),
                label: Text(widget.isArabic ? 'إضافة سائق' : 'Add Driver'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDriverForm({Driver? driver}) {
    final nameEnController = TextEditingController(text: driver?.name_en ?? '');
    final nameArController = TextEditingController(text: driver?.name_ar ?? '');
    final iqamaController = TextEditingController(
      text: driver?.iqamaNumber ?? '',
    );
    final idController = TextEditingController(text: driver?.id ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          widget.isArabic
              ? (driver == null ? 'إضافة سائق' : 'تعديل السائق')
              : (driver == null ? 'Add Driver' : 'Edit Driver'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameEnController,
              decoration: InputDecoration(
                labelText: 'Driver Name (English)',
              ),
            ),
            TextField(
              controller: nameArController,
              decoration: InputDecoration(
                labelText: 'اسم السائق (عربي)',
              ),
              textDirection: TextDirection.rtl,
            ),
            TextField(
              controller: iqamaController,
              decoration: InputDecoration(
                labelText: widget.isArabic ? 'رقم الإقامة' : 'Iqama Number',
              ),
            ),
            TextField(
              controller: idController,
              decoration: InputDecoration(
                labelText: widget.isArabic
                    ? 'الرقم الوظيفي'
                    : 'Functional Number (ID)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameEnController.text.isNotEmpty &&
                  nameArController.text.isNotEmpty &&
                  iqamaController.text.isNotEmpty &&
                  idController.text.isNotEmpty) {
                final newDriver = Driver(
                  id: idController.text,
                  name_en: nameEnController.text,
                  name_ar: nameArController.text,
                  iqamaNumber: iqamaController.text,
                );
                if (driver == null) {
                  _dataService.addDriver(newDriver);
                } else {
                  _dataService.updateDriver(newDriver);
                }
                Navigator.pop(context);
              }
            },
            child: Text(widget.isArabic ? 'حفظ' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _deleteDriver(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.isArabic ? 'تأكيد الحذف' : 'Confirm Delete'),
        content: Text(
          widget.isArabic
              ? 'هل أنت متأكد أنك تريد حذف هذا السائق؟'
              : 'Are you sure you want to delete this driver?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _dataService.deleteDriver(id);
              Navigator.pop(context);
            },
            child: Text(widget.isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesTab() {
    return StreamBuilder<List<Vehicle>>(
      stream: _dataService.getVehiclesStream(),
      builder: (context, snapshot) {
        final vehicles = snapshot.data ?? [];
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = vehicles[index];
                  return ListTile(
                    leading: const Icon(Icons.local_shipping),
                    title: Text(
                      '${vehicle.vehicleType} - ${vehicle.doorNumber}',
                    ),
                    subtitle: Text(
                      '${widget.isArabic ? 'CWC' : 'CWC'}: ${vehicle.id}\n${widget.isArabic ? 'نوع المركبة' : 'Type'}: ${vehicle.vehicleType}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showVehicleForm(vehicle: vehicle),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteVehicle(vehicle.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: FloatingActionButton.extended(
                onPressed: () => _showVehicleForm(),
                icon: const Icon(Icons.add),
                label: Text(widget.isArabic ? 'إضافة مركبة' : 'Add Vehicle'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showVehicleForm({Vehicle? vehicle}) {
    final idController = TextEditingController(text: vehicle?.id ?? '');
    final typeController = TextEditingController(
      text: vehicle?.vehicleType ?? '',
    );
    final doorController = TextEditingController(
      text: vehicle?.doorNumber ?? '',
    );
    final vehicleTypeController = TextEditingController(
      text: vehicle?.vehicleType ?? '',
    );
    final areaController = TextEditingController(text: vehicle?.area ?? '');
    final plateController = TextEditingController(
      text: vehicle?.plateNumber ?? '',
    );
    String? selectedDriverId = vehicle?.assignedDriverId;
    String? selectedSupervisorId = vehicle?.assignedSupervisorId;
    String? selectedForemanId = vehicle?.assignedForemanId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return StreamBuilder<List<Driver>>(
            stream: _dataService.getDriversStream(),
            builder: (context, driversSnapshot) {
              return StreamBuilder<List<Supervisor>>(
                stream: _dataService.getSupervisorsStream(),
                builder: (context, supervisorsSnapshot) {
                  return StreamBuilder<List<Foreman>>(
                    stream: _dataService.getForemenStream(),
                    builder: (context, foremenSnapshot) {
                      final drivers = driversSnapshot.data ?? [];
                      final supervisors = supervisorsSnapshot.data ?? [];
                      final foremen = (foremenSnapshot.data ?? [])
                          .where(
                            (f) =>
                                selectedSupervisorId == null ||
                                f.supervisorId == selectedSupervisorId,
                          )
                          .toList();
                      return AlertDialog(
                        title: Text(
                          widget.isArabic
                              ? (vehicle == null
                                    ? 'إضافة مركبة'
                                    : 'تعديل المركبة')
                              : (vehicle == null
                                    ? 'Add Vehicle'
                                    : 'Edit Vehicle'),
                        ),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: idController,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic ? 'CWC' : 'CWC',
                                ),
                              ),
                              TextField(
                                controller: typeController,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'نوع المعدة'
                                      : 'Vehicle Type',
                                ),
                              ),
                              TextField(
                                controller: doorController,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'رقم الباب'
                                      : 'Door Number',
                                ),
                              ),
                              TextField(
                                controller: areaController,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'المنطقة'
                                      : 'Area',
                                ),
                              ),
                              TextField(
                                controller: plateController,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'رقم اللوحة'
                                      : 'Plate Number',
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                value: selectedDriverId,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'تعيين السائق'
                                      : 'Assign Driver',
                                ),
                                items: drivers
                                    .map(
                                      (d) => DropdownMenuItem(
                                        value: d.id,
                                        child: Text(
                                          widget.isArabic ? d.name_ar : d.name_en,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => selectedDriverId = val),
                              ),
                              DropdownButtonFormField<String>(
                                value: selectedSupervisorId,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'تعيين المشرف'
                                      : 'Assign Supervisor',
                                ),
                                items: supervisors
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s.id,
                                        child: Text(
                                          widget.isArabic ? s.name_ar : s.name_en,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) => setState(() {
                                  selectedSupervisorId = val;
                                  selectedForemanId = null;
                                }),
                              ),
                              DropdownButtonFormField<String>(
                                value: selectedForemanId,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'تعيين الفورمان'
                                      : 'Assign Foreman',
                                ),
                                items: foremen
                                    .map(
                                      (f) => DropdownMenuItem(
                                        value: f.id,
                                        child: Text(
                                          widget.isArabic ? f.name_ar : f.name_en,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => selectedForemanId = val),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              if (idController.text.isNotEmpty &&
                                  typeController.text.isNotEmpty) {
                                final newVehicle = Vehicle(
                                  id: idController.text,
                                  vehicleType: typeController.text,
                                  doorNumber: doorController.text,
                                  area: areaController.text,
                                  plateNumber: plateController.text,
                                  assignedDriverId: selectedDriverId,
                                  assignedSupervisorId: selectedSupervisorId,
                                  assignedForemanId: selectedForemanId,
                                );
                                if (vehicle == null) {
                                  _dataService.addVehicle(newVehicle);
                                } else {
                                  _dataService.updateVehicle(newVehicle);
                                }
                                Navigator.pop(context);
                              }
                            },
                            child: Text(widget.isArabic ? 'حفظ' : 'Save'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _deleteVehicle(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.isArabic ? 'تأكيد الحذف' : 'Confirm Delete'),
        content: Text(
          widget.isArabic
              ? 'هل أنت متأكد أنك تريد حذف هذه المركبة؟'
              : 'Are you sure you want to delete this vehicle?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _dataService.deleteVehicle(id);
              Navigator.pop(context);
            },
            child: Text(widget.isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
  }
}