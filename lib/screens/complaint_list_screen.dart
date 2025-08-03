// lib/screens/complaint_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../models/daily_complaint_entry.dart';
import '../models/supervisor.dart';
import '../models/complaint.dart';
import '../services/app_data_service.dart';

class ComplaintListScreen extends StatefulWidget {
  final ComplaintType type;
  const ComplaintListScreen({super.key, required this.type});

  @override
  State<ComplaintListScreen> createState() => _ComplaintListScreenState();
}

class _ComplaintListScreenState extends State<ComplaintListScreen> {
  final _formKey = GlobalKey<FormState>(); // Form validation ke liye
  DateTime _selectedDate = DateTime.now();
  String? _selectedSupervisorId; // <-- Iski type String? kar dein

  final _totalController = TextEditingController();
  final _solvedController = TextEditingController();

  void _addEntry() {
    if (_formKey.currentState!.validate()) {
      final service = context.read<AppDataService>();

      // supervisors ki mojooda list hasil karein
      final supervisorsList = context
          .read<
            List<Supervisor>
          >(); // Iske liye humein Provider ki zaroorat paregi

      // ID se poora Supervisor object dhoondein
      final selectedSupervisor = supervisorsList.firstWhere(
        (s) => s.id == _selectedSupervisorId,
      );

      final entry = DailyComplaintEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: widget.type,
        date: _selectedDate,
        area: selectedSupervisor.areaId, // Ab humein object mil gaya hai
        supervisorId: selectedSupervisor.id,
        totalReceived: int.tryParse(_totalController.text) ?? 0,
        totalSolved: int.tryParse(_solvedController.text) ?? 0,
      );
      service.addOrUpdateComplaintEntry(entry);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry Added Successfully!")),
      );
      setState(() {
        _selectedSupervisorId = null; // ID ko reset karein
        _totalController.clear();
        _solvedController.clear();
        _selectedDate = DateTime.now();
      });
      FocusScope.of(context).unfocus();
    }
  }

  @override
  void dispose() {
    _totalController.dispose();
    _solvedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = context.watch<AppDataService>();
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == ComplaintType.Amana
              ? l10n.amanaComplaints
              : l10n.mwmsrComplaints,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              // <-- Form widget add karein
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.addComplaint,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),

                  // Date Picker
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.date,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(DateFormat.yMMMd().format(_selectedDate)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (pickedDate != null) {
                        setState(() => _selectedDate = pickedDate);
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  // Supervisor Dropdown
                  StreamBuilder<List<Supervisor>>(
                    stream: service.getSupervisorsStream(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final supervisors = snapshot.data!;

                      // Yahan Provider add karein
                      return Provider<List<Supervisor>>.value(
                        value: supervisors,
                        child: DropdownButtonFormField<String?>(
                          // <-- Type ko String? karein
                          value: _selectedSupervisorId,
                          hint: Text(
                            isArabic ? 'اختر المشرف' : 'Select Supervisor',
                          ),
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                          ),
                          items: supervisors.map((supervisor) {
                            return DropdownMenuItem<String?>(
                              // <-- Type ko String? karein
                              value: supervisor
                                  .id, // <-- VALUE ab supervisor ki ID hai
                              child: Text(
                                isArabic
                                    ? supervisor.name_ar
                                    : supervisor.name_en,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newId) {
                            // <-- Yahan nayi ID aayegi
                            setState(() {
                              _selectedSupervisorId = newId;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return isArabic
                                  ? 'هذا الحقل مطلوب'
                                  : 'This field is required';
                            }
                            return null;
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Entry Fields
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _totalController,
                          decoration: InputDecoration(
                            labelText: l10n.totalReceived,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _solvedController,
                          decoration: InputDecoration(
                            labelText: l10n.solved,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _addEntry,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(l10n.addComplaint),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
