import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foreman.dart';
import '../models/supervisor.dart';
import '../models/user.dart';
import '../services/app_data_service.dart';
import '../auth_service.dart';
import '../l10n/app_localizations.dart';
import 'admin/ultimate_foreman_report_screen.dart';
import 'add_edit_foreman_screen.dart';

class ForemanManagementScreen extends StatefulWidget {
  const ForemanManagementScreen({super.key});

  @override
  State<ForemanManagementScreen> createState() => _ForemanManagementScreenState();
}

class _ForemanManagementScreenState extends State<ForemanManagementScreen> {
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      final appData = Provider.of<AppDataService>(context, listen: false);
      await appData.loadCurrentSupervisor();
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    } catch (e) {
      debugPrint('Error initializing foreman screen: $e');
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appData = Provider.of<AppDataService>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final bool isArabic = l10n.localeName == 'ar';

    if (_isInitializing) {
      return Scaffold(
        appBar: AppBar(title: Text(isArabic ? 'المراقبين' : 'Foremen')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Get logged-in user
    final appUser = authService.currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    debugPrint('=== ForemanManagementScreen BUILD ===');
    debugPrint('AuthService.currentUser: $appUser');
    debugPrint('Firebase currentUser uid: ${firebaseUser?.uid}, email: ${firebaseUser?.email}');

    // Supervisor ID logic - prioritize Firebase UID, then app user ID
    final chosenSupervisorId = firebaseUser?.uid ?? appUser?.id;

    debugPrint('Chosen supervisor ID for filtering: $chosenSupervisorId');

    if (chosenSupervisorId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(isArabic ? 'المراقبين' : 'Foremen')),
        body: Center(
          child: Text(
            isArabic ? 'غير مسجل دخول' : 'Not logged in',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'المراقبين الخاصين بي' : 'My Foremen')),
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
        stream: appData.getForemenStream(),
        builder: (context, snapshot) {
          debugPrint('--- Foremen stream builder called ---');
          debugPrint('Connection state: ${snapshot.connectionState}');
          debugPrint('Has data: ${snapshot.hasData}');
          debugPrint('Data length: ${snapshot.data?.length ?? 0}');
          
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            debugPrint('Foremen stream error: ${snapshot.error}');
            return Center(child: Text(isArabic ? 'خطأ في تحميل المراقبين' : 'Error loading foremen.'));
          }

          final allForemen = snapshot.data ?? [];
          debugPrint('All foremen count: ${allForemen.length}');

          // Filter foremen to only those belonging to the current supervisor
          final myForemen = allForemen.where((f) {
            final foremanSupervisorId = f.supervisorId?.toString().trim();
            final currentSupervisorId = chosenSupervisorId.toString().trim();
            debugPrint('Comparing foreman supervisor $foremanSupervisorId with current $currentSupervisorId');
            return foremanSupervisorId == currentSupervisorId;
          }).toList();

          debugPrint('Filtered foremen count: ${myForemen.length}');

          if (myForemen.isEmpty) {
            return Center(
              child: Text(
                isArabic ? 'لا يوجد مراقبين مسجلين لديك' : 'You have no foremen registered',
                style: const TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            itemCount: myForemen.length,
            itemBuilder: (context, index) {
              final foreman = myForemen[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

                  subtitle: Text(foreman.phone ?? 'No phone'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditForemanScreen(foremanToEdit: foreman),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(isArabic ? 'حذف المراقب' : 'Delete Foreman'),
                              content: Text(isArabic 
                                ? 'هل أنت متأكد أنك تريد حذف هذا المراقب؟' 
                                : 'Are you sure you want to delete this foreman?'),
                              actions: [
                                TextButton(
                                  child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                                  onPressed: () => Navigator.pop(ctx, false),
                                ),
                                TextButton(
                                  child: Text(isArabic ? 'حذف' : 'Delete'),
                                  onPressed: () => Navigator.pop(ctx, true),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            try {
                              await appData.deleteForeman(foreman.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isArabic 
                                      ? 'تم حذف المراقب بنجاح' 
                                      : 'Foreman deleted successfully'),
                                  ),
                                );
                              }
                            } catch (e) {
                              debugPrint('Error deleting foreman ${foreman.id}: $e');
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isArabic 
                                      ? 'فشل حذف المراقب' 
                                      : 'Failed to delete foreman'),
                                  ),
                                );
                              }
                            }
                          }
                        },
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UltimateForemanReportScreen(foreman: foreman),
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