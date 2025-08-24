import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth_service.dart';
import '../l10n/app_localizations.dart';
import '../models/vehicle.dart';
import '../services/app_data_service.dart';
import 'add_edit_vehicle_screen.dart';

class VehicleManagementScreen extends StatelessWidget {
  const VehicleManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appData = Provider.of<AppDataService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);

    // Get logged-in user
    final appUser = authService.currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    // Supervisor ID logic (same as ForemanManagementScreen)
    final chosenSupervisorId = (firebaseUser?.uid != null && firebaseUser!.uid.isNotEmpty)
        ? firebaseUser.uid
        : (appUser?.id?.isNotEmpty == true ? appUser!.id : null);

    if (chosenSupervisorId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.manageVehicles)),
        body: Center(
          child: Text(
            l10n.noVehiclesFound,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageVehicles)),
      body: StreamBuilder<List<Vehicle>>(
        stream: appData.getVehiclesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorLoadingVehicles));
          }

          final allVehicles = snapshot.data ?? [];

          // Filter vehicles to only those belonging to the current supervisor
          final myVehicles = allVehicles.where((v) {
            return v.supervisorId?.toString() == chosenSupervisorId.toString();
          }).toList();

          if (myVehicles.isEmpty) {
            return Center(child: Text(l10n.noVehiclesFound));
          }

          return ListView.builder(
            itemCount: myVehicles.length,
            itemBuilder: (context, index) {
              final vehicle = myVehicles[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.local_shipping, size: 40),
                  title: Text("${vehicle.doorNumber}--${vehicle.vehicleType} - ${vehicle.plateNumber}"),
                  subtitle: Text(
                    "${vehicle.roundNumber1 != null && vehicle.roundNumber1!.isNotEmpty ? " | Round 1: ${vehicle.roundNumber1}" : ""}"
                    "${vehicle.roundNumber2 != null && vehicle.roundNumber2!.isNotEmpty ? " | Round 2: ${vehicle.roundNumber2}" : ""}",
                  ),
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
                              await appData.deleteVehicle(vehicle.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.vehicleDeletedSuccess)),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.vehicleDeleteFailed)),
                                );
                              }
                            }
                          }
                        },
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditVehicleScreen(vehicleToEdit: vehicle),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditVehicleScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
