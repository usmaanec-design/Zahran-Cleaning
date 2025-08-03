// lib/screens/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/app_data_service.dart';
import '../../services/language_provider.dart';
import '../../models/supervisor.dart';
import '../../models/foreman.dart';
import '../../models/vehicle.dart';
import '../../models/driver.dart';
import 'supervisor_details_admin_screen.dart';
import '../inventory_management_screen.dart';
import 'foreman_management_admin_screen.dart';
import 'vehicle_management_admin_screen.dart';
import 'driver_management_admin_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(
      context,
      listen: false,
    ); // listen: false zaroori hai
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => langProvider.toggleLanguage(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Supervisor Summary Card (Ab StreamBuilder ke sath) ---
          StreamBuilder<List<Supervisor>>(
            stream: service.getSupervisorsStream(),
            builder: (context, snapshot) {
              final totalSupervisors = snapshot.data?.length ?? 0;
              return _buildSummaryCard(
                context: context,
                title: l10n.supervisorsSummary,
                icon: Icons.supervisor_account,
                color: Colors.blue,
                stats: {l10n.totalSupervisors: totalSupervisors.toString()},
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SupervisorDetailsAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Foreman Summary Card (Ab StreamBuilder ke sath) ---
          StreamBuilder<List<Foreman>>(
            stream: service.getForemenStream(),
            builder: (context, snapshot) {
              final totalForemen = snapshot.data?.length ?? 0;
              return _buildSummaryCard(
                context: context,
                title: l10n.foremenSummary,
                icon: Icons.groups,
                color: Colors.green,
                stats: {l10n.totalForemen: totalForemen.toString()},
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForemanManagementAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Vehicle Summary Card (Ab StreamBuilder ke sath) ---
          StreamBuilder<List<Vehicle>>(
            stream: service.getVehiclesStream(),
            builder: (context, snapshot) {
              final vehicles = snapshot.data ?? [];
              final totalVehicles = vehicles.length;
              final vehiclesInWorkshop = vehicles
                  .where((v) => v.inWorkshop)
                  .length;
              return _buildSummaryCard(
                context: context,
                title: l10n.vehiclesSummary,
                icon: Icons.local_shipping,
                color: Colors.orange,
                stats: {
                  l10n.totalVehicles: totalVehicles.toString(),
                  l10n.inWorkshop: vehiclesInWorkshop.toString(),
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VehicleManagementAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Driver Summary Card (Ab StreamBuilder ke sath) ---
          StreamBuilder<List<Driver>>(
            stream: service.getDriversStream(),
            builder: (context, snapshot) {
              final totalDrivers = snapshot.data?.length ?? 0;
              return _buildSummaryCard(
                context: context,
                title: l10n.driversSummary,
                icon: Icons.person,
                color: Colors.purple,
                stats: {l10n.totalDrivers: totalDrivers.toString()},
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DriverManagementAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // Summary Card banane ke liye ek behtar helper widget
  Widget _buildSummaryCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Map<String, String> stats,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  Icon(icon, size: 40, color: color.withOpacity(0.7)),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: stats.entries.map((entry) {
                  return Column(
                    children: [
                      Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        entry.key,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
