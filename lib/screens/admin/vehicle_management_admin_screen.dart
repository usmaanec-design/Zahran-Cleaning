// lib/screens/admin/vehicle_management_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle.dart'; // Isay import karein
import '../../services/app_data_service.dart';
import '../reports/vehicle_report_screen.dart';
import '../../services/language_provider.dart';

class VehicleManagementAdminScreen extends StatefulWidget {
  const VehicleManagementAdminScreen({super.key});

  @override
  State<VehicleManagementAdminScreen> createState() => _VehicleManagementAdminScreenState();
}

class _VehicleManagementAdminScreenState extends State<VehicleManagementAdminScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final isArabic = Provider.of<LanguageProvider>(context).isArabic;
    String t(String en, String ar) => isArabic ? ar : en;

    return Scaffold(
      appBar: AppBar(title: Text(t('All Vehicles', 'كل المركبات'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchCtrl,
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: t('Search by Door Number', 'ابحث برقم الباب'),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Vehicle>>(
              stream: appData.getVehiclesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text(t('No vehicles found.', 'لا توجد مركبات.')));
                }
                var vehicles = snapshot.data!;
                if (_query.isNotEmpty) {
                  vehicles = vehicles.where((v) =>
                    (v.doorNumber?.toString() ?? '').toLowerCase().contains(_query.toLowerCase())
                  ).toList();
                }
                if (vehicles.isEmpty) {
                  return Center(child: Text(t('No matching vehicles.', 'لا توجد مركبات مطابقة.')));
                }

                return ListView.builder(
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    return Card(
                      color: Theme.of(context).colorScheme.surface.withOpacity(0.6),
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: const Icon(Icons.local_shipping),
                        title: Text(
                          vehicle.vehicleType,
                          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${t('Door #', 'رقم الباب')}: ${vehicle.doorNumber ?? '-'}',
                          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                        ),
                        trailing: vehicle.inWorkshop
                            ? Chip(label: Text(t('In Workshop', 'في الورشة')))
                            : null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VehicleReportScreen(vehicle: vehicle),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
