// lib/screens/admin/ultimate_foreman_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import '../../models/foreman.dart';
import '../../models/supervisor.dart';
import '../../models/vehicle.dart';
import '../../services/app_data_service.dart';

class UltimateForemanReportScreen extends StatelessWidget {
  final Foreman foreman;
  const UltimateForemanReportScreen({super.key, required this.foreman});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
     appBar: AppBar(
  title: Text(
    AppLocalizations.of(context)?.localeName == 'ar'
        ? foreman.name_ar
        : foreman.name_en,
  ),
),

      body: StreamBuilder<List<dynamic>>(
        stream: Stream.fromFutures([
          appData
              .getSupervisorById(foreman.supervisorId)
              .first
              .then((s) => [s]),
          appData.getVehiclesForForeman(foreman.id).first,
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final Supervisor? supervisor = snapshot.data?[0];
          final List<Vehicle> vehicles = snapshot.data?[1] ?? [];

          return ListView(
            padding: const EdgeInsets.all(12.0),
            children: [
              _buildInfoRow(
                "Reports to Supervisor",
                supervisor?.name_en ?? 'N/A',
              ),
              // Baaki sections yahan aayenge
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
