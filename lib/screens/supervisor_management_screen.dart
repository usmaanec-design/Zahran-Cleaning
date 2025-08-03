// lib/screens/supervisor_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';
import '../l10n/app_localizations.dart';
import '../models/supervisor.dart';
import '../models/area_profile.dart';
import '../models/enriched_supervisor.dart';
import '../services/app_data_service.dart';
import '../services/user_provider.dart';
import 'supervisor_personal_dashboard.dart';

class SupervisorManagementScreen extends StatefulWidget {
  const SupervisorManagementScreen({super.key});

  @override
  State<SupervisorManagementScreen> createState() =>
      _SupervisorManagementScreenState();
}

class _SupervisorManagementScreenState
    extends State<SupervisorManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Get enriched supervisors stream
  Stream<List<EnrichedSupervisor>> _getEnrichedSupervisorsStream(
    AppDataService service,
  ) {
    return service.getEnrichedSupervisorsStream();
  }

  // Supervisor ko delete karne ke liye dialog
  void _showDeleteDialog(
    BuildContext context, {
    required Supervisor supervisor,
  }) {
    final service = Provider.of<AppDataService>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Delete Supervisor'),
          content: Text(
            'Are you sure you want to delete ${supervisor.name_en}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                service.deleteSupervisor(supervisor.id);
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // Naya supervisor shamil karne ya tarmeem karne ke liye dialog
  void _showAddEditDialog(BuildContext context, {Supervisor? supervisor}) {
    final service = Provider.of<AppDataService>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final isEditing = supervisor != null;

    final nameEnController = TextEditingController(
      text: isEditing ? supervisor.name_en : '',
    );
    final nameArController = TextEditingController(
      text: isEditing ? supervisor.name_ar : '',
    );
    final emailController = TextEditingController(
      text: isEditing ? supervisor.email : '',
    );
    final areaIdController = TextEditingController(
      text: isEditing ? supervisor.areaId : '',
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEditing ? l10n.editSupervisor : l10n.addNewSupervisor),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameEnController,
                decoration: InputDecoration(labelText: 'Name (English)'),
              ),
              TextField(
                controller: nameArController,
                decoration: InputDecoration(labelText: 'Name (Arabic)'),
              ),
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: areaIdController,
                decoration: InputDecoration(labelText: 'Area ID'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final supervisorData = Supervisor(
                  id: isEditing ? supervisor.id : DateTime.now().toString(),
                  name_en: nameEnController.text,
                  name_ar: nameArController.text,
                  email: emailController.text,
                  role: 'supervisor',
                  areaId: areaIdController.text,
                );
                if (isEditing) {
                  service.updateSupervisor(supervisorData);
                } else {
                  service.addSupervisor(supervisorData);
                }
                Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = Provider.of<AppDataService>(context, listen: false);
    // Language check for display
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manageSupervisors),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<EnrichedSupervisor>>(
        stream: _getEnrichedSupervisorsStream(service),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noSupervisorsFound,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final allEnrichedSupervisors = snapshot.data!;
          final filteredSupervisors = allEnrichedSupervisors.where((item) {
            final query = _searchController.text.toLowerCase();
            // Language-aware search - prioritize current language
            final primaryName = isArabic
                ? item.supervisor.name_ar
                : item.supervisor.name_en;
            final secondaryName = isArabic
                ? item.supervisor.name_en
                : item.supervisor.name_ar;
            final primaryArea = isArabic
                ? item.area.name_ar
                : item.area.name_en;
            final secondaryArea = isArabic
                ? item.area.name_en
                : item.area.name_ar;

            return primaryName.toLowerCase().contains(query) ||
                secondaryName.toLowerCase().contains(query) ||
                primaryArea.toLowerCase().contains(query) ||
                secondaryArea.toLowerCase().contains(query);
          }).toList();

          return Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: l10n.searchBySupervisorOrArea,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),

              // Staff Roster Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: Colors.blue[50],
                child: Row(
                  children: [
                    Icon(Icons.people, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'قائمة الموظفين' : 'Staff Roster',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${filteredSupervisors.length} Supervisors',
                      style: TextStyle(
                        color: Colors.blue[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Supervisors List
              Expanded(
                child: filteredSupervisors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No supervisors found matching your search',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredSupervisors.length,
                        itemBuilder: (context, index) {
                          final item = filteredSupervisors[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            elevation: 2,
                            child: ListTile(
                              onTap: () {
                                // Navigate to supervisor personal dashboard
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SupervisorPersonalDashboard(
                                      supervisor: item.supervisor,
                                    ),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue[100],
                                child: Text(
                                  // Language-aware initial letter
                                  (isArabic
                                              ? item.supervisor.name_ar
                                              : item.supervisor.name_en)
                                          .isNotEmpty
                                      ? (isArabic
                                                ? item.supervisor.name_ar
                                                : item.supervisor.name_en)[0]
                                            .toUpperCase()
                                      : 'S',
                                  style: TextStyle(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                // Agar Arabic hai to name_ar dikhao, warna name_en
                                isArabic
                                    ? item.supervisor.name_ar
                                    : item.supervisor.name_en,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    // Agar Arabic hai to English naam (chota) dikhao, warna Arabic naam
                                    '📍 ${isArabic ? item.supervisor.name_en : item.supervisor.name_ar}',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  // Area display - language aware
                                  Text(
                                    '📍 ${isArabic ? item.area.name_ar : item.area.name_en}',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Consumer<UserProvider>(
                                builder: (context, userProvider, child) {
                                  if (userProvider.isAdmin) {
                                    return Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () => _showAddEditDialog(
                                            context,
                                            supervisor: item.supervisor,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => _showDeleteDialog(
                                            context,
                                            supervisor: item.supervisor,
                                          ),
                                        ),
                                      ],
                                    );
                                  } else {
                                    return const SizedBox.shrink();
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isAdmin) {
            return FloatingActionButton(
              onPressed: () => _showAddEditDialog(context),
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
