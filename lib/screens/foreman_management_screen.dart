// lib/screens/foreman_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foreman.dart';
import '../models/supervisor.dart';
import '../services/app_data_service.dart';
import '../l10n/app_localizations.dart';
import 'admin/ultimate_foreman_report_screen.dart';
import 'add_edit_foreman_screen.dart';

class ForemanManagementScreen extends StatelessWidget {
  const ForemanManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    // Language check for display
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'جميع المراقبين' : 'All Foremen')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditForemanScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Foreman>>(
        stream: appData.getForemenStream(), // Foreman ka naya stream
        builder: (context, foremanSnapshot) {
          if (foremanSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (foremanSnapshot.hasError) {
            return Center(
              child: Text(
                isArabic ? 'خطأ في تحميل المراقبين' : 'Error loading foremen.',
              ),
            );
          }
          if (!foremanSnapshot.hasData || foremanSnapshot.data!.isEmpty) {
            return Center(
              child: Text(
                isArabic ? 'لم يتم العثور على مراقبين' : 'No foremen found.',
              ),
            );
          }

          final foremen = foremanSnapshot.data!;

          // Ab hum supervisors ka data bhi stream se lenge
          return StreamBuilder<List<Supervisor>>(
            stream: appData.getSupervisorsStream(), // Supervisor ka naya stream
            builder: (context, supervisorSnapshot) {
              if (supervisorSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              // Supervisor data ko ek aasan Map mein badal dein
              final supervisorMap = {
                for (var s in supervisorSnapshot.data ?? [])
                  s.id: isArabic ? s.name_ar : s.name_en,
              };

              return ListView.builder(
                itemCount: foremen.length,
                itemBuilder: (context, index) {
                  final foreman = foremen[index];
                  final supervisorName =
                      supervisorMap[foreman.supervisorId] ?? 'N/A';

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          foreman.name.isNotEmpty ? foreman.name[0] : 'F',
                        ),
                      ),
                      title: Text(
                        foreman.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        isArabic
                            ? "يتبع إلى: $supervisorName"
                            : "Reports to: $supervisorName",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditForemanScreen(
                                    foremanToEdit: foreman,
                                  ),
                                ),
                              );
                            },
                          ),
                          const Icon(Icons.arrow_forward_ios),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                UltimateForemanReportScreen(foreman: foreman),
                          ),
                        );
                      },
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
