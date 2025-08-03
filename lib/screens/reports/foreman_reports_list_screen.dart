// lib/screens/reports/foreman_reports_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/foreman.dart';
import '../../services/app_data_service.dart';
import 'foreman_report_screen.dart'; // Isay import karein

class ForemanReportsListScreen extends StatelessWidget {
  const ForemanReportsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Select Foreman for Report')),
      body: StreamBuilder<List<Foreman>>(
        stream: appData.getForemenStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No foremen found.'));
          }
          final foremen = snapshot.data!;

          return ListView.builder(
            itemCount: foremen.length,
            itemBuilder: (context, index) {
              final foreman = foremen[index];
              return Card(
                child: ListTile(
                  title: Text(foreman.name),
                  onTap: () {
                                         Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (_) => ForemanReportScreen(foreman: foreman),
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
