import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../../models/complaint.dart';
import '../../models/supervisor.dart';
import '../../models/daily_complaint_entry.dart';
import '../../services/app_data_service.dart';

class OverallComplaintReportScreen extends StatelessWidget {
  const OverallComplaintReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context, listen: false);

    return StreamBuilder<List<Supervisor>>(
      stream: service.getSupervisorsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Scaffold(body: Center(child: Text(l10n.noSupervisorsFound)));
        }

        final supervisors = snapshot.data!;

        return DefaultTabController(
          length: 2, // Amana and MWMSR tabs
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.complaintReports),
              bottom: TabBar(
                indicatorColor: Theme.of(context).primaryColor,
                tabs: [
                  Tab(text: l10n.amanaComplaints),
                  Tab(text: l10n.mwmsrComplaints),
                ],
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  "${l10n.reportForDate} ${DateFormat.yMMMM().format(DateTime.now())}",
                  style: const TextStyle(fontSize: 12.0, color: Colors.white70),
                ),
                titlePadding: const EdgeInsets.only(bottom: 40.0, left: 16.0),
              ),
            ),
            body: TabBarView(
              children: [
                _buildReportList(
                  context,
                  supervisors,
                  service,
                  ComplaintType.Amana,
                  l10n,
                ),
                _buildReportList(
                  context,
                  supervisors,
                  service,
                  ComplaintType.MWMSR,
                  l10n,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportList(
    BuildContext context,
    List<Supervisor> supervisors,
    AppDataService service,
    ComplaintType type,
    AppLocalizations l10n,
  ) {
    // Tamam entries ko supervisor ke hisab se group karein
    final entriesBySupervisor = <String, List<DailyComplaintEntry>>{};
    for (var supervisor in supervisors) {
      entriesBySupervisor[supervisor.id] = service.getEntriesForSupervisor(
        supervisor.id,
        type,
      );
    }

    return ListView.builder(
      itemCount: supervisors.length,
      itemBuilder: (context, index) {
        final supervisor = supervisors[index];
        final entries = entriesBySupervisor[supervisor.id] ?? [];
        final stats = service.getComplaintStatsFromEntries(
          supervisor.id,
          type,
        ); // Kul ginti

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ExpansionTile(
            // Isse list ko khol aur band kar sakte hain
            title: Text(
              "${supervisor.name_en} (${supervisor.areaId})",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Pending: ${stats['pending']}"),
            children: [
              // Kul Summary
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn(
                      l10n.totalReceived,
                      stats['received'].toString(),
                      Colors.blue,
                    ),
                    _buildStatColumn(
                      l10n.solved,
                      stats['solved'].toString(),
                      Colors.green,
                    ),
                    _buildStatColumn(
                      l10n.pending,
                      stats['pending'].toString(),
                      Colors.orange,
                    ),
                  ],
                ),
              ),
              const Divider(),
              // Rozana ki tafseeli report
              if (entries.isNotEmpty)
                DataTable(
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Received')),
                    DataColumn(label: Text('Solved')),
                  ],
                  rows: entries.map((entry) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(DateFormat('dd-MM-yy').format(entry.date)),
                        ),
                        DataCell(Text(entry.totalReceived.toString())),
                        DataCell(Text(entry.totalSolved.toString())),
                      ],
                    );
                  }).toList(),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "No entries found for this supervisor.",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatColumn(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(title, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
