import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../l10n/app_localizations.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';

class MarkAttendancePanelScreen extends StatefulWidget {
  const MarkAttendancePanelScreen({super.key});
  @override
  State<MarkAttendancePanelScreen> createState() =>
      _MarkAttendancePanelScreenState();
}

class _MarkAttendancePanelScreenState extends State<MarkAttendancePanelScreen> {
  String? _loadingSupervisorId;
  Future<void> _markForSupervisor(Supervisor supervisor) async {
    setState(() => _loadingSupervisorId = supervisor.id);
    final service = Provider.of<AppDataService>(context, listen: false);

    // Check if attendance already marked today
    final hasMarkedToday = await service.hasMarkedAttendanceToday(
      supervisor.id,
    );
    if (hasMarkedToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Attendance already marked for this supervisor today."),
        ),
      );
      setState(() => _loadingSupervisorId = null);
      return;
    }
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are disabled.');
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied)
          throw Exception('Location permissions are denied');
      }
      if (permission == LocationPermission.deniedForever)
        throw Exception('Location permissions are permanently denied.');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      await service.markAttendance(
        supervisor.id,
        position.latitude,
        position.longitude,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Attendance marked for " + supervisor.name_en)),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: " + e.toString())));
    } finally {
      setState(() => _loadingSupervisorId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.markAttendancePanel)),
      body: StreamBuilder<List<Supervisor>>(
        stream: Provider.of<AppDataService>(
          context,
          listen: false,
        ).getSupervisorsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noSupervisorsFoundCta));
          }

          final supervisors = snapshot.data!;
          return ListView.builder(
            itemCount: supervisors.length,
            itemBuilder: (context, index) {
              final supervisor = supervisors[index];
              final isLoading = _loadingSupervisorId == supervisor.id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      supervisor.name_en.isNotEmpty
                          ? supervisor.name_en[0]
                          : '',
                    ),
                  ),
                  title: Text(supervisor.name_en),
                  subtitle: Text(supervisor.areaId),
                  trailing: ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => _markForSupervisor(supervisor),
                    icon: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.location_on),
                    label: Text(l10n.mark),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
