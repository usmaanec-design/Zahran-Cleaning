import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/vehicle.dart';
import '../services/app_data_service.dart';
import 'add_edit_vehicle_screen.dart';

class VehicleManagementScreen extends StatelessWidget {
  const VehicleManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageVehicles)),
      body: StreamBuilder<List<Vehicle>>(
        stream: Provider.of<AppDataService>(
          context,
          listen: false,
        ).getVehiclesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noVehiclesFound));
          }
          final vehicles = snapshot.data!;
          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.local_shipping, size: 40),
                  title: Text(
                    "${vehicle.vehicleType} - ${vehicle.plateNumber}",
                  ),
                  subtitle: Text(
                    "${l10n.doorNumber}: ${vehicle.doorNumber} | ${l10n.area}: ${vehicle.area}",
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddEditVehicleScreen(vehicleToEdit: vehicle),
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
