import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth_service.dart';
import '../l10n/app_localizations.dart';
import '../models/driver.dart';
import '../models/vehicle.dart';
import '../services/app_data_service.dart';

class DriverManagementScreen extends StatelessWidget {
  const DriverManagementScreen({super.key});

  void _showAddEditDriverDialog(BuildContext context, {Driver? driver}) {
    final service = Provider.of<AppDataService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final isEditing = driver != null;
    final l10n = AppLocalizations.of(context)!;
    final isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    // Get current supervisor ID
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final appUser = authService.currentUser;
    final supervisorId = (firebaseUser?.uid != null && firebaseUser!.uid.isNotEmpty)
        ? firebaseUser.uid
        : (appUser?.id?.isNotEmpty == true ? appUser!.id : null);

    final nameEnController = TextEditingController(
      text: isEditing ? driver!.name_en : '',
    );
    final nameArController = TextEditingController(
      text: isEditing ? driver!.name_ar : '',
    );
    final areaController = TextEditingController(
      text: isEditing ? driver!.area : '',
    );
    final iqamaController = TextEditingController(
      text: isEditing ? driver!.iqamaNumber : '',
    );
    final workDaysController = TextEditingController(
      text: isEditing ? driver!.totalWorkDays.toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? l10n.editDriver : l10n.addDriver),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(labelText: 'Driver Name (English)'),
                ),
                TextField(
                  controller: nameArController,
                  decoration: InputDecoration(labelText: 'اسم السائق (عربي)'),
                  textDirection: TextDirection.rtl,
                ),
                TextField(
                  controller: areaController,
                  decoration: InputDecoration(labelText: l10n.driverArea),
                ),
                TextField(
                  controller: iqamaController,
                  decoration: InputDecoration(labelText: l10n.iqamaNumber),
                ),
                TextField(
                  controller: workDaysController,
                  decoration: InputDecoration(labelText: l10n.totalWorkDays),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameEnController.text.isEmpty || nameArController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.enterBothNames)),
                  );
                  return;
                }

                final newDriver = Driver(
                  id: isEditing ? driver!.id : DateTime.now().toString(),
                  name_en: nameEnController.text.trim(),
                  name_ar: nameArController.text.trim(),
                  area: areaController.text.trim(),
                  iqamaNumber: iqamaController.text.trim(),
                  totalWorkDays: int.tryParse(workDaysController.text) ?? 0,
                  supervisorId: supervisorId,
                );

                if (isEditing) {
                  service.updateDriver(newDriver);
                } else {
                  service.addDriver(newDriver);
                }

                Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appData = Provider.of<AppDataService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    // Get logged-in user
    final appUser = authService.currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    // Supervisor ID logic
    final chosenSupervisorId = (firebaseUser?.uid != null && firebaseUser!.uid.isNotEmpty)
        ? firebaseUser.uid
        : (appUser?.id?.isNotEmpty == true ? appUser!.id : null);

    if (chosenSupervisorId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.driverManagement)),
        body: Center(
          child: Text(
            l10n.noDriversAdded,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driverManagement),
        backgroundColor: Colors.purple,
      ),
      body: StreamBuilder<List<Driver>>(
        stream: appData.getDriversStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorLoadingData));
          }

          final allDrivers = snapshot.data ?? [];

          // Filter drivers to only those belonging to the current supervisor
          final myDrivers = allDrivers.where((d) {
            return d.supervisorId?.toString() == chosenSupervisorId.toString();
          }).toList();

          if (myDrivers.isEmpty) {
            return Center(child: Text(l10n.noDriversAdded));
          }

          return StreamBuilder<List<Vehicle>>(
            stream: appData.getVehiclesStream(),
            builder: (context, vehicleSnapshot) {
              if (vehicleSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final allVehicles = vehicleSnapshot.data ?? [];

              return ListView.builder(
                itemCount: myDrivers.length,
                itemBuilder: (context, index) {
                  final driver = myDrivers[index];
                  
                  // Find the vehicle assigned to this driver
                  final assignedVehicle = allVehicles.firstWhere(
                    (vehicle) => vehicle.assignedDriverId == driver.id,
                    orElse: () => Vehicle(id: '', plateNumber: '', supervisorId: ''),
                  );

                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.person_pin,
                        size: 40,
                        color: Colors.purple,
                      ),
                      title: Text(
                        isArabic ? driver.name_ar : driver.name_en,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "Iqama: ${driver.iqamaNumber}\n"
                        "Assigned Vehicle: ${assignedVehicle.id.isNotEmpty ? assignedVehicle.doorNumber : 'Not Assigned'}",
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(l10n.confirm),
                                  content: Text(l10n.confirmDelete),
                                  actions: [
                                    TextButton(
                                      child: Text(l10n.cancel),
                                      onPressed: () => Navigator.pop(ctx, false),
                                    ),
                                    TextButton(
                                      child: Text(l10n.delete),
                                      onPressed: () => Navigator.pop(ctx, true),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                try {
                                  await appData.deleteDriver(driver.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(l10n.deleteSuccess)),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(l10n.deleteFailed)),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showAddEditDriverDialog(context, driver: driver),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDriverDialog(context),
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add),
      ),
    );
  }
}