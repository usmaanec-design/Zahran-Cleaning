// lib/screens/admin/ultimate_supervisor_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/supervisor.dart';
import '../../models/foreman.dart';
import '../../models/vehicle.dart';
import '../../models/driver.dart';
import '../../models/attendance_log.dart';
import '../../models/complaint.dart';
import '../../models/daily_complaint_entry.dart';
import '../../models/labour.dart';
import '../../services/app_data_service.dart';
import '../../services/inventory_provider.dart';

class UltimateSupervisorReportScreen extends StatelessWidget {
  final Supervisor supervisor;
  const UltimateSupervisorReportScreen({super.key, required this.supervisor});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(title: Text(supervisor.name_en)),
      body: StreamBuilder<List<Foreman>>(
        stream: appData.getForemenForArea(supervisor.areaId),
        builder: (context, foremanSnapshot) {
          return StreamBuilder<List<Vehicle>>(
            stream: appData.getVehiclesForSupervisor(supervisor.id),
            builder: (context, vehicleSnapshot) {
              return StreamBuilder<List<Driver>>(
                stream: appData.getDriversStream(),
                builder: (context, driverSnapshot) {
                  return StreamBuilder<List<AttendanceLog>>(
                    stream: appData.getAttendanceStream(),
                    builder: (context, attendanceSnapshot) {
                      return StreamBuilder<List<Complaint>>(
                        stream: appData.getComplaintsStream(),
                        builder: (context, complaintSnapshot) {
                          return StreamBuilder<List<Labour>>(
                            stream: appData.getLabourStream(),
                            builder: (context, labourSnapshot) {
                              if (foremanSnapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  vehicleSnapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  driverSnapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  attendanceSnapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  complaintSnapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  labourSnapshot.connectionState ==
                                      ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final foremen = foremanSnapshot.data ?? [];
                              final vehicles = vehicleSnapshot.data ?? [];
                              final drivers = driverSnapshot.data ?? [];
                              final attendanceLogs =
                                  attendanceSnapshot.data ?? [];
                              final complaints = complaintSnapshot.data ?? [];
                              final labourList = labourSnapshot.data ?? [];

                              // Filter data for this supervisor
                              final supervisorVehicles = vehicles
                                  .where(
                                    (v) =>
                                        v.assignedSupervisorId == supervisor.id,
                                  )
                                  .toList();
                              final supervisorDrivers = drivers
                                  .where((d) => d.area == supervisor.areaId)
                                  .toList(); // Filter by area since no supervisorId
                              final supervisorAttendance = attendanceLogs
                                  .where((a) => a.supervisorId == supervisor.id)
                                  .toList();
                              final supervisorComplaints = complaints
                                  .where((c) => c.supervisorId == supervisor.id)
                                  .toList();
                              final supervisorLabour = labourList
                                  .where(
                                    (l) =>
                                        foremen.any((f) => f.id == l.foremanId),
                                  )
                                  .toList(); // Filter by foremen under this supervisor

                              final totalLabour = foremen.fold<int>(
                                0,
                                (sum, f) => sum + f.totalAssignedLabour,
                              );

                              return ListView(
                                padding: const EdgeInsets.all(12.0),
                                children: [
                                  _buildQuickStats(
                                    context,
                                    foremen.length,
                                    supervisorVehicles.length,
                                    totalLabour,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildForemenSection(context, foremen),
                                  const SizedBox(height: 20),
                                  _buildVehiclesSection(
                                    context,
                                    supervisorVehicles,
                                    supervisorDrivers,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildAttendanceSection(
                                    context,
                                    supervisorAttendance,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildComplaintsSection(
                                    context,
                                    supervisorComplaints,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildLabourSection(
                                    context,
                                    supervisorLabour,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildInventorySection(
                                    context,
                                    inventoryProvider,
                                    foremen,
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildQuickStats(
    BuildContext context,
    int fCount,
    int vCount,
    int lCount,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(context, "Foremen", fCount.toString(), Icons.groups),
        _buildStatItem(
          context,
          "Vehicles",
          vCount.toString(),
          Icons.local_shipping,
        ),
        _buildStatItem(context, "Labour", lCount.toString(), Icons.engineering),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Icon(icon, color: Theme.of(context).primaryColor, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildForemenSection(BuildContext context, List<Foreman> foremen) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Foremen (${foremen.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...foremen.map(
              (foreman) => ListTile(
                leading: CircleAvatar(child: Text(foreman.name[0])),
                title: Text(foreman.name),
                subtitle: Text(
                  'Round: ${foreman.roundNumber} | Labour: ${foreman.totalAssignedLabour}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesSection(
    BuildContext context,
    List<Vehicle> vehicles,
    List<Driver> drivers,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vehicles (${vehicles.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...vehicles.map((vehicle) {
              final assignedDriver = drivers.firstWhere(
                (d) => d.id == vehicle.assignedDriverId,
                orElse: () => Driver(id: '', name: 'Unassigned', area: ''),
              );
              return ListTile(
                leading: const Icon(Icons.local_shipping),
                title: Text(vehicle.vehicleType),
                subtitle: Text(
                  'Door: ${vehicle.doorNumber} | Driver: ${assignedDriver.name}',
                ),
                trailing: vehicle.inWorkshop
                    ? const Chip(label: Text('In Workshop'))
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSection(
    BuildContext context,
    List<AttendanceLog> attendance,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Attendance (${attendance.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...attendance
                .take(5)
                .map(
                  (log) => ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(DateFormat.yMMMd().format(log.timestamp)),
                    subtitle: Text(DateFormat.jm().format(log.timestamp)),
                    trailing: Text(
                      '${log.latitude.toStringAsFixed(4)}, ${log.longitude.toStringAsFixed(4)}',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintsSection(
    BuildContext context,
    List<Complaint> complaints,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Complaints (${complaints.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...complaints
                .take(5)
                .map(
                  (complaint) => ListTile(
                    leading: const Icon(Icons.report_problem),
                    title: Text(
                      '${complaint.type.name} - ${complaint.complaintNumber}',
                    ),
                    subtitle: Text(complaint.status.name),
                    trailing: Text(
                      DateFormat.yMMMd().format(complaint.dateReceived),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabourSection(BuildContext context, List<Labour> labour) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Labour (${labour.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...labour.map(
              (labour) => ListTile(
                leading: const Icon(Icons.engineering),
                title: Text(labour.name),
                subtitle: Text('Foreman ID: ${labour.foremanId}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventorySection(
    BuildContext context,
    InventoryProvider inventoryProvider,
    List<Foreman> foremen,
  ) {
    final foremanIds = foremen.map((f) => f.id).toList();
    final inventory = inventoryProvider.itemAssignments
        .where((item) => foremanIds.contains(item.foremanId))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inventory Items (${inventory.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...inventory.map(
              (item) => ListTile(
                leading: const Icon(Icons.inventory),
                title: Text(item.itemName),
                subtitle: Text('Quantity: ${item.quantity}'),
                trailing: Text(
                  'Foreman: ${foremen.firstWhere(
                    (f) => f.id == item.foremanId,
                    orElse: () => Foreman(id: '', name: 'Unknown', supervisorId: '', roundNumber: ''),
                  ).name}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
