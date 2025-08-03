import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/driver.dart';
import '../models/vehicle.dart';
import '../services/app_data_service.dart';

class DriverManagementScreen extends StatelessWidget {
  const DriverManagementScreen({super.key});

  void _showAddEditDriverDialog(BuildContext context, {Driver? driver}) {
    final service = Provider.of<AppDataService>(context, listen: false);
    final isEditing = driver != null;
    final l10n = AppLocalizations.of(context)!;

    final nameController = TextEditingController(
      text: isEditing ? driver!.name : '',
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
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.driverName),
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
                final newDriver = Driver(
                  id: isEditing ? driver!.id : DateTime.now().toString(),
                  name: nameController.text,
                  area: areaController.text,
                  iqamaNumber: iqamaController.text,
                  totalWorkDays: int.tryParse(workDaysController.text) ?? 0,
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driverManagement),
        backgroundColor: Colors.purple,
      ),
      body: StreamBuilder<List<Driver>>(
        stream: Provider.of<AppDataService>(
          context,
          listen: false,
        ).getDriversStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noDriversAdded));
          }
          final drivers = snapshot.data!;
          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];
              // Vehicle assignment will be handled separately
              final assignedVehicle = 'Not Assigned';

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(
                    Icons.person_pin,
                    size: 40,
                    color: Colors.purple,
                  ),
                  title: Text(
                    driver.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Iqama: ${driver.iqamaNumber}\nAssigned Vehicle: $assignedVehicle",
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () =>
                        _showAddEditDriverDialog(context, driver: driver),
                  ),
                ),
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
