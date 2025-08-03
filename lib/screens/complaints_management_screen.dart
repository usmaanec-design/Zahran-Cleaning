// lib/screens/complaints_management_screen.dart

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/complaint.dart';
import 'complaint_list_screen.dart';
import 'reports/overall_complaint_report_screen.dart';

class ComplaintsManagementScreen extends StatelessWidget {
  const ComplaintsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageComplaints)),
      body: ListView(
        padding: const EdgeInsets.all(8.0),
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              l10n.individualComplaintTracking,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListTile(
            title: Text(l10n.amanaComplaints),
            leading: const Icon(Icons.business, color: Colors.blue),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ComplaintListScreen(type: ComplaintType.Amana),
              ),
            ),
          ),
          ListTile(
            title: Text(l10n.mwmsrComplaints),
            leading: const Icon(Icons.home_work, color: Colors.green),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ComplaintListScreen(type: ComplaintType.MWMSR),
              ),
            ),
          ),
          const Divider(thickness: 1, height: 32),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              l10n.reportsAnalysis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListTile(
            title: Text(l10n.complaintReports),
            leading: const Icon(Icons.bar_chart, color: Colors.purple),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const OverallComplaintReportScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
