// lib/screens/admin/driver_management_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import '../../models/driver.dart'; // Isay import karein
import '../../services/app_data_service.dart';

class DriverManagementAdminScreen extends StatelessWidget {
  const DriverManagementAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('All Drivers')),
      body: StreamBuilder<List<Driver>>(
        stream: appData.getDriversStream(), // Naya stream
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No drivers found.'));
          }
          final drivers = snapshot.data!;

          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];
             return Card(
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  child: ListTile(
    leading: const Icon(Icons.person),
    title: Text(
      AppLocalizations.of(context)?.localeName == 'ar'
          ? driver.name_ar
          : driver.name_en,
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    subtitle: Text("Iqama: ${driver.iqamaNumber}"),
  ),
);

            },
          );
        },
      ),
    );
  }
}
