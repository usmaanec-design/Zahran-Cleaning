// lib/screens/admin/supervisor_details_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/supervisor.dart';
import '../../services/app_data_service.dart';
import 'ultimate_supervisor_report_screen.dart';
// import 'add_edit_supervisor_screen.dart'; // This file doesn't exist yet

class SupervisorDetailsAdminScreen extends StatelessWidget {
  const SupervisorDetailsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('All Supervisors')),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     Navigator.of(context).push(
      //       MaterialPageRoute(builder: (_) => const AddEditSupervisorScreen()),
      //   );
      //   },
      //   child: const Icon(Icons.add),
      // ),
      body: StreamBuilder<List<Supervisor>>(
        stream: appData.getSupervisorsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No supervisors found.'));
          }
          final supervisors = snapshot.data!;

          return ListView.builder(
            itemCount: supervisors.length,
            itemBuilder: (context, index) {
              final supervisor = supervisors[index];
              return Card(
                child: ListTile(
                  title: Text(supervisor.name_en),
                  subtitle: Text(supervisor.areaId),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UltimateSupervisorReportScreen(
                          supervisor: supervisor,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
