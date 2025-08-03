// lib/screens/admin/vehicle_management_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle.dart'; // Isay import karein
import '../../services/app_data_service.dart';

class VehicleManagementAdminScreen extends StatelessWidget {
  const VehicleManagementAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('All Vehicles')),
      body: StreamBuilder<List<Vehicle>>(
        stream: appData.getVehiclesStream(), // Naya stream
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No vehicles found.'));
          }
          final vehicles = snapshot.data!;

          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.local_shipping),
                  title: Text(
                    vehicle.vehicleType,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Door #: ${vehicle.doorNumber}"),
                  trailing: vehicle.inWorkshop
                      ? const Chip(label: Text('In Workshop'))
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
