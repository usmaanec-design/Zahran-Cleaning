import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../models/daily_complaint_entry.dart';
import '../models/supervisor.dart';
import '../models/complaint.dart';
import '../services/app_data_service.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Add this import

class ComplaintListScreen extends StatefulWidget {
  final ComplaintType type;
  const ComplaintListScreen({super.key, required this.type});

  @override
  State<ComplaintListScreen> createState() => _ComplaintListScreenState();
}

class _ComplaintListScreenState extends State<ComplaintListScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  Supervisor? _currentSupervisor; // Store current supervisor data

  final _totalController = TextEditingController();
  final _solvedController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentSupervisor();
  }

  void _loadCurrentSupervisor() {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final service = context.read<AppDataService>();
    service.getSupervisorById(user.uid).listen((supervisor) {
      if (mounted) {
        setState(() {
          _currentSupervisor = supervisor;
        });
      }
    });
  }
}

  void _addEntry() {
    if (_formKey.currentState!.validate() && _currentSupervisor != null) {
      final service = context.read<AppDataService>();

      final entry = DailyComplaintEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: widget.type,
        date: _selectedDate,
        area: _currentSupervisor!.areaId,
        supervisorId: _currentSupervisor!.id,
        totalReceived: int.tryParse(_totalController.text) ?? 0,
        totalSolved: int.tryParse(_solvedController.text) ?? 0,
      );

      service.addOrUpdateComplaintEntry(entry);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry Added Successfully!")),
      );

      setState(() {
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
    final bool isArabic = l10n.localeName == 'ar';

    if (_currentSupervisor == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.addComplaint,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),

                  // Current Supervisor Info
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.supervisor,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isArabic 
                          ? _currentSupervisor!.name_ar 
                          : _currentSupervisor!.name_en,
                    ),
                  ),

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
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return isArabic
                                  ? 'هذا الحقل مطلوب'
                                  : 'This field is required';
                            }
                            return null;
                          },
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
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return isArabic
                                  ? 'هذا الحقل مطلوب'
                                  : 'This field is required';
                            }
                            return null;
                          },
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