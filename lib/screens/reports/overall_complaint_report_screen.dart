import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../models/supervisor.dart';
import '../../models/daily_complaint_entry.dart';
import '../../models/complaint.dart';
import '../../services/app_data_service.dart';

class OverallComplaintReportScreen extends StatelessWidget {
  const OverallComplaintReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context, listen: false);
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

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

        // Filter supervisors to only include current user
        final supervisors = snapshot.data!
            .where((supervisor) => supervisor.id == currentUserId)
            .toList();

        if (supervisors.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.complaintReports)),
            body: Center(child: Text(l10n.noDataAvailable)),
          );
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.complaintReports),
              bottom: TabBar(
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
                  supervisors.first, // Only current supervisor
                  ComplaintType.Amana,
                  l10n,
                ),
                _buildReportList(
                  context,
                  supervisors.first, // Only current supervisor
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
    Supervisor supervisor,
    ComplaintType type,
    AppLocalizations l10n,
  ) {
    final service = Provider.of<AppDataService>(context, listen: false);

    return FutureBuilder<List<DailyComplaintEntry>>(
      future: service.getEntriesForSupervisor(supervisor.id, type),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final entries = snapshot.data!;
        if (entries.isEmpty) {
          return Center(
            child: Text(
              l10n.noEntriesFound,
              style: const TextStyle(color: Colors.grey),
            ),
          );
        }

        final totalReceived = entries.fold(
          0,
          (sum, entry) => sum + entry.totalReceived,
        );
        final totalSolved = entries.fold(
          0,
          (sum, entry) => sum + entry.totalSolved,
        );
        final pending = totalReceived - totalSolved;

        return Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      "${supervisor.name_en} (${supervisor.areaId})",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn(
                          l10n.totalReceived,
                          '$totalReceived',
                          Colors.blue,
                        ),
                        _buildStatColumn(
                          l10n.solved,
                          '$totalSolved',
                          Colors.green,
                        ),
                        _buildStatColumn(
                          l10n.pending,
                          '$pending',
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: DataTable(
                          columnSpacing: 20,
                          horizontalMargin: 12,
                          columns: [
                            DataColumn(
                              label: Text(l10n.date),
                              tooltip: l10n.date,
                            ),
                            DataColumn(
                              label: Text(l10n.received),
                              numeric: true,
                              tooltip: l10n.received,
                            ),
                            DataColumn(
                              label: Text(l10n.solved),
                              numeric: true,
                              tooltip: l10n.solved,
                            ),
                            DataColumn(
                              label: Text(l10n.pending),
                              numeric: true,
                              tooltip: l10n.pending,
                            ),
                          ],
                          rows: entries.map((entry) {
                            final entryPending = entry.totalReceived - entry.totalSolved;
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(DateFormat('dd-MM-yy').format(entry.date)),
                                ),
                                DataCell(
                                  Center(child: Text(entry.totalReceived.toString())),
                                ),
                                DataCell(
                                  Center(child: Text(entry.totalSolved.toString())),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      entryPending.toString(),
                                      style: TextStyle(
                                        color: entryPending > 0
                                            ? Colors.red
                                            : Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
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