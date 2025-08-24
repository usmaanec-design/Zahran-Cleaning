import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/supervisor.dart';
import '../../services/app_data_service.dart';
import '../../models/complaint.dart';
import '../../models/foreman.dart';
import '../../models/vehicle.dart';

class SingleSupervisorReportScreen extends StatelessWidget {
  final Supervisor supervisor;
  const SingleSupervisorReportScreen({super.key, required this.supervisor});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context);

    return Scaffold(
      appBar: AppBar(title: Text(supervisor.name_en)),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Basic Information Card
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

          // Resources Summary Section
          StreamBuilder<List<Foreman>>(
            stream: service.getForemenForSupervisor(supervisor.id),
            builder: (context, foremenSnapshot) {
              if (foremenSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (foremenSnapshot.hasError) {
                return Text('Error loading foremen: ${foremenSnapshot.error}');
              }

              return StreamBuilder<List<Vehicle>>(
                stream: service.getVehiclesForSupervisor(supervisor.id),
                builder: (context, vehiclesSnapshot) {
                  if (vehiclesSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (vehiclesSnapshot.hasError) {
                    return Text('Error loading vehicles: ${vehiclesSnapshot.error}');
                  }

                  final foremen = foremenSnapshot.data ?? [];
                  final vehicles = vehiclesSnapshot.data ?? [];

                  final foremanCount = foremen.length;
                  final vehicleCount = vehicles.length;
                  final labourCount = foremen.fold<int>(
                    0, 
                    (sum, f) => sum + (f.totalAssignedLabour ?? 0)
                  );

                  return Column(
                    children: [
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
                    ],
                  );
                },
              );
            },
          ),

          // Complaints Report Section
          Text(
            "Complaints Handled",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          FutureBuilder<Map<String, int>>(
            future: service.getComplaintStatsForSupervisor(
              supervisor.id,
              ComplaintType.Amana,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Error loading complaints: ${snapshot.error}');
              }
              return _buildComplaintCard(
                l10n.amanaComplaints,
                snapshot.data ?? {'received': 0, 'solved': 0, 'pending': 0},
                context,
              );
            },
          ),
          FutureBuilder<Map<String, int>>(
            future: service.getComplaintStatsForSupervisor(
              supervisor.id,
              ComplaintType.MWMSR,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Error loading complaints: ${snapshot.error}');
              }
              return _buildComplaintCard(
                l10n.mwmsrComplaints,
                snapshot.data ?? {'received': 0, 'solved': 0, 'pending': 0},
                context,
              );
            },
          ),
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
                _buildComplaintStat(
                  l10n.solved, 
                  stats['solved'].toString()
                ),
                _buildComplaintStat(
                  l10n.pending, 
                  stats['pending'].toString()
                ),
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