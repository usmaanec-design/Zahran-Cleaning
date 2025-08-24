// lib/screens/reports/foreman_reports_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zahrancleaning/l10n/app_localizations.dart';
import '../../models/foreman.dart';
import '../../services/app_data_service.dart';
import '../../services/language_provider.dart';
import 'foreman_report_screen.dart';

class ForemanReportsListScreen extends StatefulWidget {
  const ForemanReportsListScreen({super.key});

  @override
  State<ForemanReportsListScreen> createState() => _ForemanReportsListScreenState();
}

class _ForemanReportsListScreenState extends State<ForemanReportsListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataService>(context, listen: false);
    final isArabic = Provider.of<LanguageProvider>(context).isArabic;

    String t(String en, String ar) => isArabic ? ar : en;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('Foremen Reports', 'تقارير الفورمين')),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: t('Search foreman by name...', 'ابحث بالاسم...'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: StreamBuilder<List<Foreman>>(
              stream: appData.getforemenStreamadmin(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? [];
                final filtered = _query.isEmpty
                    ? items
                    : items.where((f) {
                        final name = isArabic ? f.name_ar : f.name_en;
                        return name.toLowerCase().contains(_query);
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(child: Text(t('No foremen found.', 'لا يوجد فورمان.')));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final foreman = filtered[index];
                    final title = isArabic ? foreman.name_ar : foreman.name_en;
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(title),
                        subtitle: Text(t('Tap to view summary', 'اضغط لعرض الملخص')),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ForemanReportScreen(foreman: foreman),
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

  Widget _helperRow(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
