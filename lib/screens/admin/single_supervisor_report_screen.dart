// lib/screens/admin/single_supervisor_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/supervisor.dart';
import '../../services/app_data_service.dart';
import '../../models/complaint.dart';

class SingleSupervisorReportScreen extends StatelessWidget {
  final Supervisor supervisor;
  const SingleSupervisorReportScreen({super.key, required this.supervisor});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context);

    // Is supervisor se mutaliq tamam data calculate karein
    final foremanCount = service.foremen
        .where((f) => f.supervisorId == supervisor.id)
        .length;
    final vehicleCount = service.vehicles
        .where((v) => v.assignedSupervisorId == supervisor.id)
        .length;
    final labourCount = service.foremen
        .where((f) => f.supervisorId == supervisor.id)
        .fold<int>(0, (sum, f) => sum + f.totalAssignedLabour);
    final amanaStats = service.getComplaintStatsForSupervisor(
      supervisor.id,
      ComplaintType.Amana,
    );
    final mwmsrStats = service.getComplaintStatsForSupervisor(
      supervisor.id,
      ComplaintType.MWMSR,
    );

    return Scaffold(
      appBar: AppBar(title: Text(supervisor.name_en)),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Buniyadi Maloomat
          Card(
            child: ListTile(
              title: Text(
                supervisor.name_en,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(supervisor.areaId),
              leading: const Icon(Icons.person, size: 40),
            ),
          ),
          const SizedBox(height: 16),

          // Resources ki Summary
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildStatChip(
                "Foremen",
                foremanCount.toString(),
                Icons.groups,
                Colors.green,
              ),
              _buildStatChip(
                "Vehicles",
                vehicleCount.toString(),
                Icons.local_shipping,
                Colors.orange,
              ),
              _buildStatChip(
                "Labour",
                labourCount.toString(),
                Icons.engineering,
                Colors.grey,
              ),
            ],
          ),
          const Divider(height: 32),

          // Complaints ki Report
          Text(
            "Complaints Handled",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _buildComplaintCard(l10n.amanaComplaints, amanaStats, context),
          _buildComplaintCard(l10n.mwmsrComplaints, mwmsrStats, context),

          // Yahan aap Attendance aur Inventory ki summary bhi shamil kar sakte hain
        ],
      ),
    );
  }

  Widget _buildStatChip(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Chip(
      avatar: Icon(icon, color: color),
      label: Text(
        "$label: $value",
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      padding: const EdgeInsets.all(12),
    );
  }

  Widget _buildComplaintCard(
    String title,
    Map<String, int> stats,
    BuildContext context,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildComplaintStat(
                  l10n.totalReceived,
                  stats['received'].toString(),
                ),
                _buildComplaintStat(l10n.solved, stats['solved'].toString()),
                _buildComplaintStat(l10n.pending, stats['pending'].toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
