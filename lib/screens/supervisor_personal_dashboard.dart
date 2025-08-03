import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/supervisor.dart';
import '../models/foreman.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';
import '../models/attendance_log.dart';
import '../models/complaint.dart';
import '../models/labour.dart';
import '../models/inventory_item.dart';
import '../services/app_data_service.dart';
import '../services/inventory_provider.dart';
import '../l10n/app_localizations.dart';

class SupervisorPersonalDashboard extends StatelessWidget {
  final Supervisor supervisor;

  const SupervisorPersonalDashboard({super.key, required this.supervisor});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool isArabic = l10n.localeName == 'ar';
    final appData = Provider.of<AppDataService>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? supervisor.name_ar : supervisor.name_en),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Supervisor Info Card
            _buildSupervisorInfoCard(context, isArabic),
            const SizedBox(height: 20),

            // Summary Statistics Cards
            _buildSummaryCards(context, appData, isArabic),
            const SizedBox(height: 20),

            // Today's Complaints Status
            _buildTodayComplaintsSection(context, appData, isArabic),
            const SizedBox(height: 20),

            // Detailed Lists
            _buildDetailedListsSection(
              context,
              appData,
              inventoryProvider,
              isArabic,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupervisorInfoCard(BuildContext context, bool isArabic) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.blue.shade100,
              child: Icon(
                Icons.supervisor_account,
                size: 30,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? supervisor.name_ar : supervisor.name_en,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Area: ${supervisor.areaId}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${supervisor.id}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(
    BuildContext context,
    AppDataService appData,
    bool isArabic,
  ) {
    return StreamBuilder<List<Foreman>>(
      stream: appData.getForemenForArea(supervisor.areaId),
      builder: (context, foremanSnapshot) {
        return StreamBuilder<List<Vehicle>>(
          stream: appData.getVehiclesForSupervisor(supervisor.id),
          builder: (context, vehicleSnapshot) {
            return StreamBuilder<List<AttendanceLog>>(
              stream: appData.getAttendanceStream(),
              builder: (context, attendanceSnapshot) {
                final foremen = foremanSnapshot.data ?? [];
                final vehicles = vehicleSnapshot.data ?? [];
                final attendanceLogs = attendanceSnapshot.data ?? [];

                // Calculate real-time statistics
                final totalLabour = foremen.fold<int>(
                  0,
                  (sum, f) => sum + f.totalAssignedLabour,
                );
                final todayAttendance = attendanceLogs
                    .where(
                      (log) =>
                          log.supervisorId == supervisor.id &&
                          log.timestamp.year == DateTime.now().year &&
                          log.timestamp.month == DateTime.now().month &&
                          log.timestamp.day == DateTime.now().day,
                    )
                    .length;

                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      context,
                      icon: Icons.groups,
                      title: isArabic ? 'المراقبين' : 'Foremen',
                      value: foremen.length.toString(),
                      color: Colors.green,
                      onTap: () => _navigateToForemanManagement(context),
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.local_shipping,
                      title: isArabic ? 'المركبات' : 'Vehicles',
                      value: vehicles.length.toString(),
                      color: Colors.orange,
                      onTap: () => _navigateToVehicleManagement(context),
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.engineering,
                      title: isArabic ? 'العمال' : 'Labour',
                      value: totalLabour.toString(),
                      color: Colors.blue,
                      onTap: () => _navigateToLabourManagement(context),
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.event_available,
                      title: isArabic ? 'الحضور' : 'Attendance',
                      value: todayAttendance.toString(),
                      color: Colors.purple,
                      onTap: () => _navigateToAttendanceManagement(context),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Navigation methods
  void _navigateToForemanManagement(BuildContext context) {
    Navigator.pushNamed(context, '/foreman-management');
  }

  void _navigateToVehicleManagement(BuildContext context) {
    Navigator.pushNamed(context, '/vehicle-management');
  }

  void _navigateToLabourManagement(BuildContext context) {
    Navigator.pushNamed(context, '/labour-management');
  }

  void _navigateToAttendanceManagement(BuildContext context) {
    Navigator.pushNamed(context, '/attendance-management');
  }

  void _navigateToInventoryManagement(BuildContext context) {
    Navigator.pushNamed(context, '/inventory-management');
  }

  void _navigateToComplaintsManagement(BuildContext context) {
    Navigator.pushNamed(context, '/complaints-management');
  }

  Widget _buildTodayComplaintsSection(
    BuildContext context,
    AppDataService appData,
    bool isArabic,
  ) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'شكاوى اليوم' : 'Today\'s Complaints',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Complaint>>(
              stream: appData.getComplaintsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final complaints = snapshot.data!;
                final today = DateTime.now();
                final todayComplaints = complaints
                    .where(
                      (c) =>
                          c.supervisorId == supervisor.id &&
                          c.dateReceived.year == today.year &&
                          c.dateReceived.month == today.month &&
                          c.dateReceived.day == today.day,
                    )
                    .toList();

                final amanaComplaints = todayComplaints
                    .where((c) => c.type == ComplaintType.Amana)
                    .toList();
                final mwmsrComplaints = todayComplaints
                    .where((c) => c.type == ComplaintType.MWMSR)
                    .toList();

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildComplaintCard(
                            context,
                            title: isArabic ? 'أمانة' : 'Amana',
                            received: amanaComplaints.length,
                            solved: amanaComplaints
                                .where(
                                  (c) => c.status == ComplaintStatus.Solved,
                                )
                                .length,
                            color: Colors.red,
                            onTap: () =>
                                _navigateToComplaintsManagement(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildComplaintCard(
                            context,
                            title: isArabic ? 'MWMSR' : 'MWMSR',
                            received: mwmsrComplaints.length,
                            solved: mwmsrComplaints
                                .where(
                                  (c) => c.status == ComplaintStatus.Solved,
                                )
                                .length,
                            color: Colors.blue,
                            onTap: () =>
                                _navigateToComplaintsManagement(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _navigateToComplaintsManagement(context),
                      icon: const Icon(Icons.add),
                      label: Text(isArabic ? 'شكوى جديدة' : 'New Complaint'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                );

                return Row(
                  children: [
                    Expanded(
                      child: _buildComplaintCard(
                        context,
                        title: isArabic ? 'أمانة' : 'Amana',
                        received: amanaComplaints.length,
                        solved: amanaComplaints
                            .where((c) => c.status == ComplaintStatus.Solved)
                            .length,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildComplaintCard(
                        context,
                        title: isArabic ? 'MWMSR' : 'MWMSR',
                        received: mwmsrComplaints.length,
                        solved: mwmsrComplaints
                            .where((c) => c.status == ComplaintStatus.Solved)
                            .length,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintCard(
    BuildContext context, {
    required String title,
    required int received,
    required int solved,
    required Color color,
    VoidCallback? onTap,
  }) {
    final pending = received - solved;

    return Card(
      color: color.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _buildComplaintStat(
                      'Received',
                      received.toString(),
                      color,
                    ),
                  ),
                  Expanded(
                    child: _buildComplaintStat(
                      'Solved',
                      solved.toString(),
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildComplaintStat(
                      'Pending',
                      pending.toString(),
                      Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  Widget _buildDetailedListsSection(
    BuildContext context,
    AppDataService appData,
    InventoryProvider inventoryProvider,
    bool isArabic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isArabic ? 'التفاصيل' : 'Detailed Lists',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Foremen List
        _buildListCard(
          context,
          title: isArabic ? 'المراقبين' : 'Foremen',
          icon: Icons.groups,
          color: Colors.green,
          stream: appData.getForemenForArea(supervisor.areaId),
          itemBuilder: (foreman) => ListTile(
            leading: const Icon(Icons.person),
            title: Text(foreman.name),
            subtitle: Text('Labour: ${foreman.totalAssignedLabour}'),
            trailing: Text(foreman.roundNumber),
          ),
        ),

        const SizedBox(height: 12),

        // Vehicles List
        _buildListCard(
          context,
          title: isArabic ? 'المركبات' : 'Vehicles',
          icon: Icons.local_shipping,
          color: Colors.orange,
          stream: appData.getVehiclesForSupervisor(supervisor.id),
          itemBuilder: (vehicle) => ListTile(
            leading: const Icon(Icons.local_shipping),
            title: Text(vehicle.doorNumber),
            subtitle: Text(vehicle.vehicleType),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: vehicle.inWorkshop ? Colors.red : Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                vehicle.inWorkshop ? 'Workshop' : 'Operational',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Labour List
        _buildListCard(
          context,
          title: isArabic ? 'العمال' : 'Labour',
          icon: Icons.engineering,
          color: Colors.blue,
          stream: appData.getLabourStream(),
          itemBuilder: (labour) {
            // Filter labour by supervisor's foremen
            return StreamBuilder<List<Foreman>>(
              stream: appData.getForemenForArea(supervisor.areaId),
              builder: (context, foremanSnapshot) {
                final foremen = foremanSnapshot.data ?? [];
                final isUnderSupervisor = foremen.any(
                  (f) => f.id == labour.foremanId,
                );

                if (!isUnderSupervisor) return const SizedBox.shrink();

                return ListTile(
                  leading: const Icon(Icons.engineering),
                  title: Text(labour.name),
                  subtitle: Text('Foreman ID: ${labour.foremanId}'),
                  trailing: const Icon(Icons.person),
                );
              },
            );
          },
        ),

        const SizedBox(height: 12),

        // Inventory List
        _buildListCard(
          context,
          title: isArabic ? 'المخزون' : 'Inventory',
          icon: Icons.inventory_2,
          color: Colors.brown,
          stream: Stream.value(inventoryProvider.itemAssignments),
          itemBuilder: (item) {
            // Filter inventory by supervisor's foremen
            return StreamBuilder<List<Foreman>>(
              stream: appData.getForemenForArea(supervisor.areaId),
              builder: (context, foremanSnapshot) {
                final foremen = foremanSnapshot.data ?? [];
                final isUnderSupervisor = foremen.any(
                  (f) => f.id == item.foremanId,
                );

                if (!isUnderSupervisor) return const SizedBox.shrink();

                return ListTile(
                  leading: const Icon(Icons.inventory_2),
                  title: Text(item.itemName ?? 'Unknown Item'),
                  subtitle: Text('Quantity: ${item.quantity ?? 0}'),
                  trailing: Text(
                    DateFormat(
                      'MMM dd',
                    ).format(item.dateAssigned ?? DateTime.now()),
                  ),
                  onTap: () => _navigateToInventoryManagement(context),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildListCard<T>(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Stream<List<T>> stream,
    required Widget Function(T) itemBuilder,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<T>>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = snapshot.data!;
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'No ${title.toLowerCase()} found',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }

                return Column(
                  children: items.map((item) => itemBuilder(item)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
