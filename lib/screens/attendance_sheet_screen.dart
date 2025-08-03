import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/attendance_log.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';

class AttendanceSheetScreen extends StatelessWidget {
  const AttendanceSheetScreen({super.key});
  Future<void> _launchMap(double lat, double lon, BuildContext context) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open the map.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendanceSheet)),
      body: StreamBuilder<List<AttendanceLog>>(
        stream: Provider.of<AppDataService>(
          context,
          listen: false,
        ).getAttendanceStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noAttendanceRecords));
          }

          final logs = snapshot.data!;
          logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return StreamBuilder<List<Supervisor>>(
            stream: Provider.of<AppDataService>(
              context,
              listen: false,
            ).getSupervisorsStream(),
            builder: (context, supervisorSnapshot) {
              if (!supervisorSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final supervisorMap = {
                for (var s in supervisorSnapshot.data!) s.id: s.name_en,
              };
              return ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final supervisorName =
                      supervisorMap[log.supervisorId] ?? 'Unknown';
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          supervisorName.isNotEmpty ? supervisorName[0] : '?',
                        ),
                      ),
                      title: Text(
                        supervisorName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${l10n.date}: ${DateFormat.yMMMd().format(log.timestamp)} | ${l10n.time}: ${DateFormat.jm().format(log.timestamp)}",
                          ),
                          InkWell(
                            onTap: () => _launchMap(
                              log.latitude,
                              log.longitude,
                              context,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Text(
                                l10n.viewOnMap,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
