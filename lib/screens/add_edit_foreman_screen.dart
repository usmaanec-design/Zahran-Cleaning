import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/foreman.dart';
import '../services/app_data_service.dart';
import '../auth_service.dart'; // Import the AuthService

class AddEditForemanScreen extends StatefulWidget {
  final Foreman? foremanToEdit;
  const AddEditForemanScreen({super.key, this.foremanToEdit});

  @override
  State<AddEditForemanScreen> createState() => _AddEditForemanScreenState();
}

class _AddEditForemanScreenState extends State<AddEditForemanScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameEnController,
      _nameArController,
      _phoneController,
      _roundNumberController,
      _totalAssignedLabourController;
  String? _currentSupervisorId; // Will store the logged-in supervisor's ID

  @override
  void initState() {
    super.initState();
    final f = widget.foremanToEdit;

    _nameEnController = TextEditingController(text: f?.name_en ?? '');
    _nameArController = TextEditingController(text: f?.name_ar ?? '');
    _phoneController = TextEditingController(text: f?.phone ?? '');
    _roundNumberController = TextEditingController(text: f?.roundNumber ?? '');
    _totalAssignedLabourController = TextEditingController(
      text: f?.totalAssignedLabour.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _phoneController.dispose();
    _roundNumberController.dispose();
    _totalAssignedLabourController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_nameEnController.text.trim().isEmpty || _nameArController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter foreman name in both languages')),
      );
      return;
    }

    final service = context.read<AppDataService>();

    // ✅ Always get the Firebase UID of the logged-in supervisor
    final firebaseUid = FirebaseAuth.instance.currentUser?.uid;

    if (firebaseUid == null || firebaseUid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No supervisor logged in')),
      );
      return;
    }

    debugPrint('Saving foreman with Supervisor UID: $firebaseUid');

    final foremanData = Foreman(
      id: widget.foremanToEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name_en: _nameEnController.text.trim(),
      name_ar: _nameArController.text.trim(),
      phone: _phoneController.text.trim(),
      roundNumber: _roundNumberController.text.trim(),
      supervisorId: firebaseUid, // ✅ Always use Firebase UID
      totalAssignedLabour:
          int.tryParse(_totalAssignedLabourController.text) ?? 0,
    );

    if (widget.foremanToEdit == null) {
      service.addForeman(foremanData);
    } else {
      service.updateForeman(foremanData);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool isArabic = AppLocalizations.of(context)!.localeName == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.foremanToEdit == null
              ? (isArabic ? 'إضافة مراقب' : 'Add Foreman')
              : (isArabic ? 'تعديل المراقب' : 'Edit Foreman'),
        ),
        actions: [
          IconButton(onPressed: _saveForm, icon: const Icon(Icons.save)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'سيتم تعيين المراقب لك تلقائياً' : 'Foreman will be automatically assigned to you',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameEnController,
                decoration: InputDecoration(
                  labelText: 'Foreman Name (English)',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameArController,
                decoration: InputDecoration(
                  labelText: 'اسم المراقب (عربي)',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'مطلوب' : null,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'رقم الهاتف' : 'Phone Number',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roundNumberController,
                decoration: InputDecoration(
                  labelText: l10n.roundNumber,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalAssignedLabourController,
                decoration: InputDecoration(
                  labelText: l10n.totalAssignedLabour,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    widget.foremanToEdit == null
                        ? (isArabic ? 'إضافة مراقب' : 'Add Foreman')
                        : (isArabic ? 'حفظ' : 'Save'),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}