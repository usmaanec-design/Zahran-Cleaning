// lib/screens/reports/vehicle_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle.dart';
import '../../services/language_provider.dart';
import '../../services/app_data_service.dart';

class VehicleReportScreen extends StatelessWidget {
  final Vehicle vehicle;
  const VehicleReportScreen({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final isArabic = Provider.of<LanguageProvider>(context).isArabic;
    final appData = Provider.of<AppDataService>(context, listen: false);
    String t(String en, String ar) => isArabic ? ar : en;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic
            ? '${t('Vehicle', 'المركبة')}: ${vehicle.doorNumber}'
            : '${t('Vehicle', 'المركبة')}: ${vehicle.doorNumber}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader(t('Basic Info', 'المعلومات الأساسية')),
          _kv(t('Vehicle Type', 'نوع المركبة'), vehicle.vehicleType),
          _kv(t('Door Number', 'رقم الباب'), vehicle.doorNumber),
          _kv(t('Plate Number', 'رقم اللوحة'), vehicle.plateNumber),
          _kv(t('Area', 'المنطقة'), vehicle.area),
          _kv(t('Vehicle Weight', 'وزن المركبة'), vehicle.vehicleWeight.toString()),
          const SizedBox(height: 12),
          _sectionHeader(t('Rounds', 'الجولات')),
          _kv(t('Round #1', 'جولة ١'), vehicle.roundNumber1 ?? '-'),
          _kv(t('Round #2', 'جولة ٢'), vehicle.roundNumber2 ?? '-'),
          _kv(t('Round IDs', 'معرّفات الجولات'),
              vehicle.roundIDs.isEmpty ? '-' : vehicle.roundIDs.join(', ')),
          const SizedBox(height: 12),
          _sectionHeader(t('Assignments', 'التعيينات')),
          _asyncKV(
            t('Supervisor', 'المشرف'),
            vehicle.assignedSupervisorId,
            (id) => appData.getSupervisorNameLocalized(id, arabic: isArabic),
          ),
          _asyncKV(
            t('Foreman', 'الفورمان'),
            vehicle.assignedForemanId,
            (id) => appData.getForemanNameLocalized(id, arabic: isArabic),
          ),
          _asyncKV(
            t('Driver', 'السائق'),
            vehicle.assignedDriverId,
            (id) => appData.getDriverNameLocalized(id, arabic: isArabic),
          ),
          const SizedBox(height: 12),
          _sectionHeader(t('Workshop', 'الورشة')),
          _kv(t('In Workshop', 'في الورشة'), vehicle.inWorkshop ? t('Yes', 'نعم') : t('No', 'لا')),
          if (vehicle.workshopDate != null)
            _kv(t('Workshop Date', 'تاريخ الورشة'), vehicle.workshopDate!.toLocal().toString()),
          const SizedBox(height: 12),
          _sectionHeader(t('Labour', 'العمال')),
          _kv(t('Labour 1 Name', 'اسم العامل ١'), vehicle.labour1Name ?? '-'),
          _kv(t('Labour 1 Iqama', 'إقامة العامل ١'), vehicle.labour1Iqama ?? '-'),
          _kv(t('Labour 2 Name', 'اسم العامل ٢'), vehicle.labour2Name ?? '-'),
          _kv(t('Labour 2 Iqama', 'إقامة العامل ٢'), vehicle.labour2Iqama ?? '-'),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(k, style: const TextStyle(color: Colors.black87))),
          const SizedBox(width: 8),
          Expanded(child: Text(v.isEmpty ? '-' : v)),
        ],
      ),
    );
  }

  Widget _asyncKV(
    String k,
    String? id,
    Future<String> Function(String id) resolver,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(k, style: const TextStyle(color: Colors.black87))),
          const SizedBox(width: 8),
          Expanded(
            child: id == null || id.isEmpty
                ? const Text('-')
                : FutureBuilder<String>(
                    future: resolver(id),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Text('...');
                      }
                      return Text((snap.data ?? '-'));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
