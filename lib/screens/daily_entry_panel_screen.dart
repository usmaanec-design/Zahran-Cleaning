import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/daily_complaint_entry.dart';
import '../models/complaint.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';

class DailyEntryPanelScreen extends StatelessWidget {
  final ComplaintType type;
  const DailyEntryPanelScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          type == ComplaintType.Amana ? "Amana Complaints" : "MWMSR Complaints",
        ),
      ),
      body: StreamBuilder<List<Supervisor>>(
        stream: service.getSupervisorsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No supervisors found.'));
          }
          final supervisors = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: supervisors.length,
            itemBuilder: (context, index) {
              final supervisor = supervisors[index];
              // final todayLog = service.getOrCreateLog(
              //   supervisor.id,
              //   type,
              //   DateTime.now(),
              // );
              // final totalPending = service.getTotalPendingForSupervisor(
              //   supervisor.id,
              //   type,
              // );
              // Temporary placeholder values
              final todayLog = DailyComplaintEntry(
                id: 'temp_${supervisor.id}',
                type: type,
                date: DateTime.now(),
                area: supervisor.areaId,
                supervisorId: supervisor.id,
                totalReceived: 0,
                totalSolved: 0,
              );
              final totalPending = 0;
              final statusColor = totalPending > 0
                  ? Colors.orange
                  : Colors.green;
              final statusText = totalPending > 0
                  ? "$totalPending Pending"
                  : "All Clear";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                supervisor.name_en,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                supervisor.areaId,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        "Date: ${DateFormat.yMMMd().format(DateTime.now())}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildEntryField(
                              label: "Total Received",
                              initialValue: todayLog.totalReceived,
                              onChanged: (value) {
                                // service.updateDailyCounts(
                                //   todayLog,
                                //   int.tryParse(value) ?? 0,
                                //   todayLog.totalSolved,
                                // );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildEntryField(
                              label: "Solved",
                              initialValue: todayLog.totalSolved,
                              onChanged: (value) {
                                // service.updateDailyCounts(
                                //   todayLog,
                                //   todayLog.totalReceived,
                                //   int.tryParse(value) ?? 0,
                                // );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEntryField({
    required String label,
    required int initialValue,
    required Function(String) onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue.toString(),
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      onChanged: onChanged,
    );
  }
}
