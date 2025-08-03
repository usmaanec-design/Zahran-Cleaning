// lib/screens/reports/foreman_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/foreman.dart';
import '../../models/supervisor.dart';
import '../../models/vehicle.dart';
import '../../services/app_data_service.dart';
import '../../services/inventory_provider.dart';

class ForemanReportScreen extends StatelessWidget {
  final Foreman foreman;
  const ForemanReportScreen({super.key, required this.foreman});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(title: Text('${foreman.name}\'s Report')),
      body: StreamBuilder<Supervisor?>(
        stream: appData.getSupervisorById(foreman.supervisorId),
        builder: (context, supervisorSnapshot) {
          return StreamBuilder<List<Vehicle>>(
            stream: appData.getVehiclesForForeman(foreman.id),
            builder: (context, vehicleSnapshot) {
              if (supervisorSnapshot.connectionState ==
                      ConnectionState.waiting ||
                  vehicleSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final supervisorName = supervisorSnapshot.data?.name_en ?? 'N/A';
              final vehicles = vehicleSnapshot.data ?? [];
              final inventory = inventoryProvider.itemAssignments
                  .where((i) => i.foremanId == foreman.id)
                  .toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Supervisor: $supervisorName'),
                  Text('Total Labour: ${foreman.totalAssignedLabour}'),
                  const Divider(),
                  const Text(
                    'Vehicles:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...vehicles.map(
                    (v) => Text(' • ${v.vehicleType} (${v.doorNumber})'),
                  ),
                  const Divider(),
                  const Text(
                    'Inventory:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...inventory.map(
                    (i) => Text(' • ${i.itemName} (Qty: ${i.quantity})'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
