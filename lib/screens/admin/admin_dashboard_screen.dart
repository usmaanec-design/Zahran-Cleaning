// lib/screens/admin/admin_dashboard_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/auth_service.dart';
import 'package:zahrancleaning/screens/login_screen.dart';
import '../../l10n/app_localizations.dart';
import '../../services/app_data_service.dart';
import '../../services/excel_export_service.dart';
import '../../services/language_provider.dart';
import '../../models/supervisor.dart';
import '../../models/foreman.dart';
import '../../models/vehicle.dart';
import '../../models/driver.dart';
import '../../models/complaint.dart';
import 'supervisor_details_admin_screen.dart';
import '../inventory_management_screen.dart';
import 'foreman_management_admin_screen.dart';
import 'vehicle_management_admin_screen.dart';
import 'driver_management_admin_screen.dart';
import 'before_task_create_screen.dart';
import 'task_review_screen.dart';
import '../reports/foreman_reports_list_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  void _signOut(BuildContext context, bool isArabic) async {
  try {
    // Sign out the user
    await FirebaseAuth.instance.signOut();

    // Immediately navigate to LoginScreen, removing all previous routes
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false, // Removes all previous routes
    );
  } catch (e) {
    // If an error occurs, show a SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? 'سائن آؤٹ میں مسئلہ پیش آیا' : 'Error signing out!'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(
      context,
      listen: false,
    );
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
        actions: [
          // Export icon (more visible and consistent with AppBar actions)
          IconButton(
            tooltip: langProvider.isArabic ? 'تصدير' : 'Export',
            icon: const Icon(Icons.download),
            onPressed: () => _openExportSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => langProvider.toggleLanguage(),
          ),
           IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => _signOut(context, langProvider.isArabic),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Create Before Task Quick Action ---
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.orange),
              title: Text(langProvider.isArabic ? 'إنشاء مهمة (قبل)' : 'Create Before Task'),
              subtitle: Text(langProvider.isArabic ? 'اضغط للبدء' : 'Tap to start workflow'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BeforeTaskCreateScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // --- Review After Photos ---
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.fact_check, color: Colors.green),
              title: Text(langProvider.isArabic ? 'مراجعة صور (بعد)' : 'Review After Photos'),
              subtitle: Text(langProvider.isArabic ? 'اعتماد أو رفض إرسال المشرف' : 'Approve or Reject supervisor submissions'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TaskReviewScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // --- Supervisor Summary Card ---
          StreamBuilder<List<Supervisor>>(
            stream: service.getSupervisorsStream(),
            builder: (context, snapshot) {
              final totalSupervisors = snapshot.data?.length ?? 0;
              return _buildSummaryCard(
                context: context,
                title: l10n.supervisorsSummary,
                icon: Icons.supervisor_account,
                color: Colors.blue,
                stats: {l10n.totalSupervisors: totalSupervisors.toString()},
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SupervisorDetailsAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Foreman Summary Card ---
         StreamBuilder<List<Foreman>>(
  stream: service.getforemenStreamadmin(),
  builder: (context, snapshot) {
    // Debugging output
    debugPrint('Foremen Stream Snapshot: ${snapshot.connectionState}');
    if (snapshot.hasError) {
      debugPrint('Foremen Stream Error: ${snapshot.error}');
      return Text('Error: ${snapshot.error}');
    }
    
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }

    final totalForemen = snapshot.data?.length ?? 0;
    debugPrint('Total foremen fetched: $totalForemen');
    
    return _buildSummaryCard(
      context: context,
      title: l10n.foremenSummary,
      icon: Icons.groups,
      color: Colors.green,
      stats: {l10n.totalForemen: totalForemen.toString()},
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ForemanReportsListScreen(),
          ),
        );
      },
    );
  },
),
          // --- Vehicle Summary Card ---
          StreamBuilder<List<Vehicle>>(
            stream: service.getVehiclesStream(),
            builder: (context, snapshot) {
              final vehicles = snapshot.data ?? [];
              final totalVehicles = vehicles.length;
              final vehiclesInWorkshop = vehicles
                  .where((v) => v.inWorkshop)
                  .length;
              return _buildSummaryCard(
                context: context,
                title: l10n.vehiclesSummary,
                icon: Icons.local_shipping,
                color: Colors.orange,
                stats: {
                  l10n.totalVehicles: totalVehicles.toString(),
                  l10n.inWorkshop: vehiclesInWorkshop.toString(),
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VehicleManagementAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Driver Summary Card ---
          StreamBuilder<List<Driver>>(
            stream: service.getDriversStream(),
            builder: (context, snapshot) {
              final totalDrivers = snapshot.data?.length ?? 0;
              return _buildSummaryCard(
                context: context,
                title: l10n.driversSummary,
                icon: Icons.person,
                color: Colors.purple,
                stats: {l10n.totalDrivers: totalDrivers.toString()},
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DriverManagementAdminScreen(),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // --- Pending Complaints Summary Card ---
          // StreamBuilder<List<Complaint>>(
          //   stream: service.getComplaintsStream(),
          //   builder: (context, snapshot) {
          //     final complaints = snapshot.data ?? [];
          //     final pendingComplaints = complaints
          //         .where((c) => c.status == 'Pending')
          //         .length;
          //     return _buildSummaryCard(
          //       context: context,
          //       title: l10n.pendingComplaints,
          //       icon: Icons.report_problem,
          //       color: Colors.red,
          //       stats: {
          //         l10n.totalComplaints: complaints.length.toString(),
          //         l10n.pending: pendingComplaints.toString(),
          //       },
          //       onTap: () {
          //         // You can navigate to complaints screen here if needed
          //         // Navigator.push(...);
          //       },
          //     );
          //   },
          // ),
        ],
      ),
    );
  }

  void _openExportSheet(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final appData = Provider.of<AppDataService>(context, listen: false);
    final exporter = ExcelExportService();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  leading: const Icon(Icons.summarize),
                  title: Text(lang.isArabic ? 'ملخص المشروع الكلي' : 'Total Project Summary'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _chooseFormatAndExport(
                      context: context,
                      isArabic: lang.isArabic,
                      exporter: exporter,
                    );
                  },
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    lang.isArabic ? 'المشرفون' : 'Supervisors',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Flexible(
                  child: StreamBuilder<List<Supervisor>>(
                    stream: appData.getSupervisorsStream(),
                    builder: (context, snapshot) {
                      final supervisors = List<Supervisor>.from(snapshot.data ?? []);
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (supervisors.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(lang.isArabic ? 'لا يوجد مشرفون' : 'No supervisors found'),
                        );
                      }
                      supervisors.sort((a, b) {
                        String nameA = (lang.isArabic && a.name_ar.isNotEmpty) ? a.name_ar : (a.name_en.isNotEmpty ? a.name_en : a.email);
                        String nameB = (lang.isArabic && b.name_ar.isNotEmpty) ? b.name_ar : (b.name_en.isNotEmpty ? b.name_en : b.email);
                        return nameA.toLowerCase().compareTo(nameB.toLowerCase());
                      });
                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: supervisors.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final s = supervisors[i];
                          final name = (lang.isArabic && (s.name_ar.isNotEmpty)) ? s.name_ar : (s.name_en.isNotEmpty ? s.name_en : s.email);
                          return ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(name.isNotEmpty ? name : (lang.isArabic ? 'بدون اسم' : 'No name')),
                            onTap: () async {
                              Navigator.pop(ctx);
                              await _chooseFormatAndExport(
                                context: context,
                                isArabic: lang.isArabic,
                                exporter: exporter,
                                supervisorId: s.id,
                                supervisorName: name,
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _chooseFormatAndExport({
    required BuildContext context,
    required bool isArabic,
    required ExcelExportService exporter,
    String? supervisorId,
    String? supervisorName,
  }) async {
    // Always use the root navigator's context for dialogs to avoid disposed contexts after pop()
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final choice = await showDialog<String>(
      context: rootContext,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isArabic ? 'اختر الصيغة' : 'Choose format'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!kIsWeb) ...[
                ListTile(
                  leading: const Icon(Icons.grid_on),
                  title: Text(isArabic ? 'إكسل (xlsx)' : 'Excel (.xlsx)'),
                  onTap: () => Navigator.pop(ctx, 'excel'),
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text('PDF (.pdf)'),
                onTap: () => Navigator.pop(ctx, 'pdf'),
              ),
            ],
          ),
        );
      },
    );

    if (choice == null) return;

    // lightweight progress indicator (constrained to avoid overflow)
    showDialog(
      context: rootContext,
      barrierDismissible: false,
      builder: (_) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    isArabic ? 'جارٍ التصدير...' : 'Exporting...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    bool success = false;
    Object? error;
    try {
      if (choice == 'excel') {
        await exporter.exportSummary(
          isArabic: isArabic,
          supervisorId: supervisorId,
          supervisorName: supervisorName,
        );
      } else {
        await exporter.exportSummaryPdf(
          isArabic: isArabic,
          supervisorId: supervisorId,
          supervisorName: supervisorName,
        );
      }
      success = true;
    } catch (e) {
      error = e;
    } finally {
      Navigator.of(rootContext, rootNavigator: true).pop();
    }

    if (success) {
      _showSnack(
        rootContext,
        supervisorId == null
            ? (isArabic ? 'تم إنشاء التقرير' : 'Report generated')
            : (isArabic ? 'تم إنشاء تقرير المشرف' : 'Supervisor report generated'),
      );
    } else if (error != null) {
      _showSnack(
        rootContext,
        isArabic ? 'فشل التصدير: $error' : 'Export failed: $error',
      );
    }
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Map<String, String> stats,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  Icon(icon, size: 40, color: color.withOpacity(0.7)),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: stats.entries.map((entry) {
                  return Column(
                    children: [
                      Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        entry.key,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}