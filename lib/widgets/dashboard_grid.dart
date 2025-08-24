import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class DashboardGrid extends StatelessWidget {
  final bool isArabic;
  //final VoidCallback onSupervisorManagement;
  final VoidCallback onForemanManagement;
  final VoidCallback onVehicleManagement;
  final VoidCallback onDriverManagement;
  final VoidCallback onAttendanceManagement;
  final VoidCallback onComplaintsManagement;
  final VoidCallback onInventoryManagement;
  final VoidCallback onSupervisorReports;
  final VoidCallback onForemanReports;

  const DashboardGrid({
    super.key,
    required this.isArabic,
    //required this.onSupervisorManagement,
    required this.onForemanManagement,
    required this.onVehicleManagement,
    required this.onDriverManagement,
    required this.onAttendanceManagement,
    required this.onComplaintsManagement,
    required this.onInventoryManagement,
    required this.onSupervisorReports,
    required this.onForemanReports,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      padding: const EdgeInsets.all(16),
      childAspectRatio: 1.1,
      children: [
        // _buildGridItem(
        //   context,
        //   icon: Icons.supervisor_account,
        //   title: l10n.supervisor,
        //   subtitle: l10n.manageSupervisors,
        //   color: Colors.blue,
        //   onTap: onSupervisorManagement,
        // ),
        _buildGridItem(
          context,
          icon: Icons.groups,
          title: l10n.foreman,
          subtitle: l10n.manageForemen,
          color: Colors.green,
          onTap: onForemanManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.local_shipping,
          title: l10n.vehicle,
          subtitle: l10n.manageVehicles,
          color: Colors.orange,
          onTap: onVehicleManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.person,
          title: l10n.driver,
          subtitle: l10n.manageDrivers,
          color: Colors.purple,
          onTap: onDriverManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.event_available,
          title: l10n.attendance,
          subtitle: l10n.manageAttendance,
          color: Colors.teal,
          onTap: onAttendanceManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.report_problem,
          title: l10n.complaints,
          subtitle: l10n.manageComplaints,
          color: Colors.redAccent,
          onTap: onComplaintsManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.inventory_2,
          title: l10n.inventory,
          subtitle: l10n.manageInventory,
          color: Colors.brown,
          onTap: onInventoryManagement,
        ),
        _buildGridItem(
          context,
          icon: Icons.assessment,
          title: isArabic ? ' تقرير المشرف' : 'Supervisor Reports',
          subtitle: isArabic ? 'تقارير مفصلة ' : 'Detailed Reports',
          color: Colors.brown,
          onTap: onSupervisorReports,
        ),
        _buildGridItem(
          context,
          icon: Icons.analytics,
          title: isArabic ? ' تقریر المراقب' : 'Foreman Reports',
          subtitle: isArabic ? ' تفاصيل ' : 'Foreman Details',
          color: Colors.green,
          onTap: onForemanReports,
        ),
      ],
    );
  }

  Widget _buildGridItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 32, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
