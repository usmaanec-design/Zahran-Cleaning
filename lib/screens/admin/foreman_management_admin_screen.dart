// lib/screens/admin/foreman_management_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/foreman.dart';
import '../../models/supervisor.dart';
import '../../services/app_data_service.dart';
import '../../l10n/app_localizations.dart';
import 'ultimate_foreman_report_screen.dart';

class ForemanManagementAdminScreen extends StatelessWidget {
  const ForemanManagementAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    // Language check for display
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'جميع المراقبين' : 'All Foremen')),
      body: StreamBuilder<List<Foreman>>(
        stream: appData.getForemenStream(),
        builder: (context, foremanSnapshot) {
          if (foremanSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!foremanSnapshot.hasData || foremanSnapshot.data!.isEmpty) {
            return Center(
              child: Text(
                isArabic ? 'لم يتم العثور على مراقبين' : 'No foremen found.',
              ),
            );
          }
          final foremen = foremanSnapshot.data!;

          return StreamBuilder<List<Supervisor>>(
            stream: appData.getSupervisorsStream(),
            builder: (context, supervisorSnapshot) {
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
      (AppLocalizations.of(context)?.localeName == 'ar'
              ? foreman.name_ar
              : foreman.name_en)
          .isNotEmpty
          ? (AppLocalizations.of(context)?.localeName == 'ar'
              ? foreman.name_ar[0]
              : foreman.name_en[0])
          : 'F',
    ),
  ),
  title: Text(
    AppLocalizations.of(context)?.localeName == 'ar'
        ? foreman.name_ar
        : foreman.name_en,
    style: const TextStyle(fontWeight: FontWeight.bold),
  ),


                      subtitle: Text(
                        isArabic
                            ? "يتبع إلى: $supervisorName"
                            : "Reports to: $supervisorName",
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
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
