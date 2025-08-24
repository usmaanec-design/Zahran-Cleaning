import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import 'package:zahrancleaning/widgets/smart_add_item_form.dart';
import '../../models/supervisor.dart';
import '../../models/foreman.dart';
import '../../models/vehicle.dart';
import '../../models/driver.dart';
import '../../models/attendance_log.dart';
import '../../models/complaint.dart';
import '../../models/labour.dart';
import '../../models/item_assignment.dart';
import '../../services/app_data_service.dart';
import '../../services/inventory_provider.dart';

class UltimateSupervisorReportScreen extends StatefulWidget {
  final Supervisor supervisor;
  const UltimateSupervisorReportScreen({super.key, required this.supervisor, });

  @override
  State<UltimateSupervisorReportScreen> createState() => _UltimateSupervisorReportScreenState();
}

class _UltimateSupervisorReportScreenState extends State<UltimateSupervisorReportScreen> {
  List<Foreman> _matchedForemen = [];
  bool _isLoading = true;
  String? _error;
   int _totalComplaints = 0;
  int _totalSolved = 0;
int _totalInventoryItems = 0;
List<ItemAssignment> _supervisorItems = [];
  
  int? get total => null;
  
  int? get solved => null;

  @override
  void initState() {
    super.initState();
    _loadForemen();
      _fetchSupervisorComplaints();
        _fetchSupervisorInventory(); // Add this line
  }
 




  Future<void> _loadForemen() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final appData = Provider.of<AppDataService>(context, listen: false);
      final foremen = await appData.getForemenList();

      final matchedForemen = foremen.where((f) => f.supervisorId == widget.supervisor.id).toList();

      setState(() {
        _matchedForemen = matchedForemen;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load foremen: ${e.toString()}';
        _totalComplaints = total!;
        _totalSolved = solved!;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventoryProvider = Provider.of<InventoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
  title: Text(
    '${(AppLocalizations.of(context)?.localeName == 'ar' 
        ? widget.supervisor.name_ar 
        : widget.supervisor.name_en)} Report',
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.refresh),
      onPressed: _fetchSupervisorComplaints,
    ),
  ],
),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _buildMainContent(inventoryProvider),
    );
  }
 Future<void> _fetchSupervisorComplaints() async {
    try {
      // Option 1: If using daily_complaint_entries collection with supervisor filtering
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('daily_complaint_entries')
          .where('supervisorId', isEqualTo: widget.supervisor.id)
          .get();

      int total = 0;
      int solved = 0;

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        total += (data['totalReceived'] ?? 0) as int;
        solved += (data['totalSolved'] ?? 0) as int;
      }

      // Option 2: If using individual complaints collection
      /*
      QuerySnapshot complaintsSnapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .where('supervisorId', isEqualTo: widget.supervisor.id)
          .get();

      QuerySnapshot solvedSnapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .where('supervisorId', isEqualTo: widget.supervisor.id)
          .where('status', isEqualTo: 'Solved')
          .get();

      int total = complaintsSnapshot.size;
      int solved = solvedSnapshot.size;
      */

      setState(() {
        _totalComplaints = total;
        _totalSolved = solved;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load complaints: ${e.toString()}';
        _isLoading = false;
      });
    }
  }


  Widget _buildMainContent(InventoryProvider inventoryProvider) {
    return StreamBuilder<List<Vehicle>>(
      stream: Provider.of<AppDataService>(context).getVehiclesStream(),
      builder: (context, vehicleSnapshot) {
        return StreamBuilder<List<Driver>>(
          stream: Provider.of<AppDataService>(context).getDriversStream(),
          builder: (context, driverSnapshot) {
            return StreamBuilder<List<AttendanceLog>>(
              stream: Provider.of<AppDataService>(context).getAttendanceStream(),
              builder: (context, attendanceSnapshot) {
                return StreamBuilder<List<Complaint>>(
                  stream: Provider.of<AppDataService>(context).getComplaintsStream(),
                  builder: (context, complaintSnapshot) {
                    return StreamBuilder<List<Labour>>(
                      stream: Provider.of<AppDataService>(context).getLabourStream(),
                      builder: (context, labourSnapshot) {
                        if (vehicleSnapshot.connectionState == ConnectionState.waiting ||
                            driverSnapshot.connectionState == ConnectionState.waiting ||
                            attendanceSnapshot.connectionState == ConnectionState.waiting ||
                            complaintSnapshot.connectionState == ConnectionState.waiting ||
                            labourSnapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final vehicles = vehicleSnapshot.data ?? [];
                        final drivers = driverSnapshot.data ?? [];
                        final attendanceLogs = attendanceSnapshot.data ?? [];
                        final complaints = complaintSnapshot.data ?? [];
                        final labourList = labourSnapshot.data ?? [];

                        final supervisorVehicles = vehicles
                            .where((v) => v.assignedSupervisorId == widget.supervisor.id)
                            .toList();

                        final supervisorDrivers = drivers
                            .where((d) => d.area == widget.supervisor.areaId)
                            .toList();

                        final supervisorAttendance = attendanceLogs
                            .where((a) => a.supervisorId == widget.supervisor.id)
                            .toList()
                            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

                        final supervisorComplaints = complaints
                            .where((c) => c.supervisorId == widget.supervisor.id)
                            .toList();

                       

                       final inventory = inventoryProvider.itemAssignments
    .where((item) => item.supervisorId == widget.supervisor.id)
    .toList();
                        final totalLabour = _matchedForemen.fold<int>(
                          0,
                          (sum, f) => sum + (f.totalAssignedLabour ?? 0),
                        );

                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildQuickStats(
                                context,
                                _matchedForemen.length,
                                supervisorVehicles.length,
                                totalLabour,
                              ),
                              const SizedBox(height: 20),
                            _buildVehicleAssignmentsTable(
                                context,
                                supervisorVehicles,
                                supervisorDrivers,
                              ) ,
                              const SizedBox(height: 20),
                              _buildAttendanceTable(context,supervisorAttendance),
                              const SizedBox(height: 20),
                              _buildInventoryTable(context),
                              const SizedBox(height: 20),
                              _buildForemenSection(context),
                              const SizedBox(height: 20),
                              _buildSupervisorComplaintsSection(AppLocalizations.of(context)?.localeName == 'ar'),
                             
                            ],
                          ),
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
  }

 Widget _buildQuickStats(
    BuildContext context, int foremenCount, int vehiclesCount, int labourCount) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            isArabic ? "اسمُ المراقب" : "Foremen",
            foremenCount.toString(),
            Icons.groups,
          ),
          _buildStatItem(
            isArabic ? "المركبات" : "Vehicles",
            vehiclesCount.toString(),
            Icons.local_shipping,
          ),
          _buildStatItem(
            isArabic ? "العمال" : "Labour",
            labourCount.toString(),
            Icons.engineering,
          ),
        ],
      ),
    ),
  );
}


  Widget _buildStatItem(String label, String value, IconData icon) {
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

Widget _buildVehicleAssignmentsTable(
    BuildContext context, List<Vehicle> vehicles, List<Driver> drivers) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'تعيينات المركبات' : 'Vehicle Assignments',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (vehicles.isEmpty)
            Center(
              child: Text(
                isArabic ? 'لا توجد مركبات معينة' : 'No vehicles assigned',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          if (vehicles.isNotEmpty)
           SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: DataTable(
    columns: [
      DataColumn(label: Text(isArabic ? 'رقم الباب' : 'Door #')),
      DataColumn(label: Text(isArabic ? 'النوع' : 'Type')),
      DataColumn(label: Text(isArabic ? 'اسمُ المراقب' : 'Foreman')),
      DataColumn(label: Text(isArabic ? 'الجولة #1' : 'Round #1')),
      DataColumn(label: Text(isArabic ? 'الجولة #2' : 'Round #2')),
    ],
    rows: vehicles.map((vehicle) {
      final foreman = _matchedForemen.firstWhere(
        (f) => f.id == vehicle.assignedForemanId,
        orElse: () => Foreman(
          id: '',
          name_en: 'Unassigned',
          name_ar: 'غير معين',
          supervisorId: '',
          roundNumber: '',
          phone: '',
          totalAssignedLabour: 0,
        ),
      );

      return DataRow(cells: [
        DataCell(Text(vehicle.doorNumber)),
        DataCell(Text(vehicle.vehicleType)),
        DataCell(Text(isArabic ? foreman.name_ar : foreman.name_en)),
        DataCell(Text(vehicle.roundNumber1 ?? '-')),
        DataCell(Text(vehicle.roundNumber2 ?? '-')),
      ]);
    }).toList(),
  ),
)

        ],
      ),
    ),
  );
}

// Helper to open Google Maps
Future<void> _openMap(double lat, double lng) async {
  final url = Uri.parse("https://www.google.com/maps?q=$lat,$lng");
  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not launch $url';
  }
}
Widget _buildAttendanceTable(
    BuildContext context, List<AttendanceLog> attendance) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

  return Card(
    elevation: 4,
    margin: const EdgeInsets.all(8), // Added margin to prevent edge overflow
    child: Padding(
      padding: const EdgeInsets.all(12), // Reduced padding slightly
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Prevent vertical expansion
        children: [
          Text(
            isArabic ? 'الحضور الأخير' : 'Recent Attendance',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (attendance.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  isArabic ? 'لا توجد سجلات حضور' : 'No attendance records',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
          if (attendance.isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4, // Limit height
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24, // Added spacing between columns
                  dataRowMinHeight: 40, // Set minimum row height
                  dataRowMaxHeight: 80, // Set maximum row height
                  columns: [
                    DataColumn(
                      label: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: 100),
                        child: Text(isArabic ? 'التاريخ' : 'Date'),
                      ),
                    ),
                    DataColumn(
                      label: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: 80),
                        child: Text(isArabic ? 'الوقت' : 'Time'),
                      ),
                    ),
                    DataColumn(
                      label: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: 150),
                        child: Text(isArabic ? 'الموقع' : 'Location'),
                      ),
                    ),
                  ],
                  rows: attendance.take(10).map((log) {
                    return DataRow(
                      cells: [
                        DataCell(
                          ConstrainedBox(
                            constraints: BoxConstraints(minWidth: 100),
                            child: Text(DateFormat.yMMMd().format(log.timestamp)),
                          ),
                        ),
                        DataCell(
                          ConstrainedBox(
                            constraints: BoxConstraints(minWidth: 80),
                            child: Text(DateFormat.jm().format(log.timestamp)),
                          ),
                        ),
                        DataCell(
                          ConstrainedBox(
                            constraints: BoxConstraints(minWidth: 150),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${log.latitude.toStringAsFixed(4)}, ${log.longitude.toStringAsFixed(4)}',
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () => _openMap(log.latitude, log.longitude),
                                  child: Text(
                                    isArabic ? 'عرض الخريطة' : 'View Map',
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}


// Updated inventory fetching method
Future<void> _fetchSupervisorInventory() async {
  try {
    setState(() {
      _isLoading = true;
    });

    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('itemAssignments')
        .where('supervisorId', isEqualTo: widget.supervisor.id)
        .get();

    List<ItemAssignment> items = querySnapshot.docs.map((doc) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      
      // Convert Timestamp to DateTime if needed
      DateTime dateAssigned;
      if (data['dateAssigned'] is Timestamp) {
        dateAssigned = (data['dateAssigned'] as Timestamp).toDate();
      } else if (data['dateAssigned'] is String) {
        dateAssigned = DateTime.parse(data['dateAssigned'] as String);
      } else {
        dateAssigned = DateTime.now(); // fallback
      }

      return ItemAssignment(
        id: doc.id,
        itemName: data['itemName'] as String? ?? '',
        quantity: data['quantity'] as int? ?? 0,
        foremanId: data['foremanId'] as String? ?? '',
        supervisorId: data['supervisorId'] as String? ?? '',
        dateAssigned: dateAssigned,
        itemId: data['itemId'] as String? ?? '',
      );
    }).toList();

    setState(() {
      _totalInventoryItems = items.length;
      _supervisorItems = items;
      _isLoading = false;
    });
  } catch (e) {
    setState(() {
      _error = 'Failed to load inventory: ${e.toString()}';
      _isLoading = false;
    });
    print('Error loading inventory: $e');
  }
}

// Updated inventory widget
Widget _buildInventoryTable(BuildContext context) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

  return Card(
    elevation: 4,
    margin: const EdgeInsets.all(16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'المخزون' : 'Inventory',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Total items count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isArabic ? 'إجمالي العناصر:' : 'Total Items:'),
              Text(
                _totalInventoryItems.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          
          // Detailed items list
          const SizedBox(height: 16),
          Text(
            isArabic ? 'العناصر المفصلة' : 'Detailed Items',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildInventoryItemsList(context),
        ],
      ),
    ),
  );
}

// Updated items list widget
Widget _buildInventoryItemsList(BuildContext context) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';
  final foremen = _matchedForemen;

  if (_supervisorItems.isEmpty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          isArabic ? 'لا توجد عناصر' : 'No items found',
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      columns: [
        DataColumn(label: Text(isArabic ? 'اسم العنصر' : 'Item Name')),
        DataColumn(label: Text(isArabic ? 'الكمية' : 'Quantity'), numeric: true),
        DataColumn(label: Text(isArabic ? 'تاريخ التعيين' : 'Assigned Date')),
        DataColumn(label: Text(isArabic ? ' اسمُ المراقب' : 'Foreman')),
      ],
      rows: _supervisorItems.map((item) {
        // Find foreman name
        final foreman = foremen.firstWhere(
  (f) => f.id == item.foremanId,
  orElse: () => Foreman(
    id: '',
    name_en: 'Unassigned',
    name_ar: 'غير معين',
    supervisorId: '',
    roundNumber: '',
    phone: '',
    totalAssignedLabour: 0,
  ),


        );

        return DataRow(
          cells: [
            DataCell(Text(item.itemName)),
            DataCell(Text(item.quantity.toString())),
            DataCell(Text(DateFormat('yyyy-MM-dd').format(item.dateAssigned))),
         DataCell(Text(isArabic ? foreman.name_ar : foreman.name_en)),

          ],
        );
      }).toList(),
    ),
  );
}
 Widget _buildForemenSection(BuildContext context) {
  final bool isArabic = AppLocalizations.of(context)?.localeName == 'ar';

  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'اسمُ المراقب (${_matchedForemen.length})'
                : 'Foremen (${_matchedForemen.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_matchedForemen.isEmpty)
            Center(
              child: Text(
                isArabic ? 'لا يوجد مشرفون معينون' : 'No foremen assigned',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          if (_matchedForemen.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(
                    label: Text(
                      isArabic ? 'اسم المشرف' : 'Foreman Name',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      isArabic ? 'إجمالي العمال' : 'Total Labour',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      isArabic ? 'الجولة' : 'Round',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      isArabic ? 'رقم الهاتف' : 'Phone',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: _matchedForemen.map((foreman) {
                  return DataRow(
                    cells: [
                      DataCell(
                       Text(
  (isArabic ? foreman.name_ar : foreman.name_en) 
      ?? (isArabic ? 'غير معروف' : 'Unknown'),
  style: const TextStyle(fontWeight: FontWeight.w500),
),

                      ),
                      DataCell(
                        Center(
                          child: Text(
                            (foreman.totalAssignedLabour ?? 0).toString(),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(foreman.roundNumber ?? '-'),
                      ),
                      DataCell(
                        Text(foreman.phone ?? '-'),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    ),
  );
}

 Widget _buildSupervisorComplaintsSection(bool isArabic) {
    return Center(
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.all(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
  isArabic ? widget.supervisor.name_ar : widget.supervisor.name_en,
  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
),

              const SizedBox(height: 20),
              _buildComplaintStatItem(
                isArabic ? 'إجمالي الشكاوى' : 'Total Complaints',
                _totalComplaints.toString(),
                Icons.report_problem,
              ),
              const SizedBox(height: 20),
              _buildComplaintStatItem(
                isArabic ? 'تم حلها' : 'Solved',
                '$_totalSolved (${_getSolvedPercentage()}%)',
                Icons.check_circle,
                isSolved: true,
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: _getSolvedPercentage() / 100,
                backgroundColor: Colors.grey[200],
                color: Colors.green,
                minHeight: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintStatItem(String title, String value, IconData icon, {bool isSolved = false}) {
    return Column(
      children: [
        Icon(icon, size: 40, color: isSolved ? Colors.green : Colors.blue),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isSolved ? Colors.green : Colors.blue,
          ),
        ),
      ],
    );
  }

  double _getSolvedPercentage() {
    return _totalComplaints > 0 
        ? ((_totalSolved / _totalComplaints) * 100).roundToDouble()
        : 0;
  }
  
}


