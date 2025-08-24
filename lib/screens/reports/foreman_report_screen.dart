// lib/screens/reports/foreman_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import '../../models/foreman.dart';
import '../../models/supervisor.dart';
import '../../models/vehicle.dart';
import '../../services/app_data_service.dart';
import '../../services/inventory_provider.dart';
import '../../services/language_provider.dart';

class ForemanReportScreen extends StatelessWidget {
  final Foreman foreman;
  const ForemanReportScreen({super.key, required this.foreman});

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(
      context,
      listen: false,
    );
    final isArabic = Provider.of<LanguageProvider>(context).isArabic;
    String t(String en, String ar) => isArabic ? ar : en;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic
              ? '${foreman.name_ar} - ${t('Report', 'تقرير')}'
              : '${foreman.name_en} ${t('Report', 'تقرير')}',
        ),
      ),

      body: StreamBuilder<Supervisor?>(
        stream: appData.getSupervisorById(foreman.supervisorId),
        builder: (context, supervisorSnapshot) {
          return StreamBuilder<List<Vehicle>>(
            stream: appData.getVehiclesForForeman(foreman.id),
            builder: (context, vehicleSnapshot) {
              if (supervisorSnapshot.connectionState ==
                      ConnectionState.waiting ||
                  vehicleSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final supervisorName = isArabic
                  ? (supervisorSnapshot.data?.name_ar ?? 'N/A')
                  : (supervisorSnapshot.data?.name_en ?? 'N/A');
              final vehicles = vehicleSnapshot.data ?? [];
              final inventory = inventoryProvider.itemAssignments
                  .where((i) => i.foremanId == foreman.id)
                  .toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('${t('Supervisor', 'المشرف')}: $supervisorName'),
                  Text('${t('Total Labour', 'إجمالي العمال')}: ${foreman.totalAssignedLabour}'),
                  const Divider(),
                  Text(
                    t('Vehicles:', 'المركبات:'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...vehicles.map(
                    (v) => Text(' • ${v.vehicleType} (${v.doorNumber})'),
                  ),
                  const Divider(),
                  Text(
                    t('Inventory:', 'المخزون:'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...inventory.map(
                    (i) => Text(' • ${i.itemName} (${t('Qty', 'الكمية')}: ${i.quantity})'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
