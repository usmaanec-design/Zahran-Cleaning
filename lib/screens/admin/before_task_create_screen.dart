import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zahrancleaning/services/location_service.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/supervisor.dart';
import '../../models/task_record.dart';
import '../../services/app_data_service.dart';
import '../../services/task_service.dart';
import '../../services/cloudinary_service.dart';

class BeforeTaskCreateScreen extends StatefulWidget {
  const BeforeTaskCreateScreen({super.key});

  @override
  State<BeforeTaskCreateScreen> createState() => _BeforeTaskCreateScreenState();
}

class _BeforeTaskCreateScreenState extends State<BeforeTaskCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  String? _selectedSupervisorId;
  File? _beforeImage;
  String? _beforeImageUrl;
  GeoPoint? _capturedLocation; // live location captured at photo time
  bool _isSubmitting = false;
  bool _isUploading = false;
  String get _qrData => 'task:${DateTime.now().millisecondsSinceEpoch}';

  // Simple runtime i18n helper for this screen (avoids needing codegen)
  String _t(BuildContext context, String en, String ar) {
    final localeCode = Localizations.localeOf(context).languageCode.toLowerCase();
    return localeCode == 'ar' ? ar : en;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (file != null) {
      setState(() {
        _beforeImage = File(file.path);
      });
      // Capture live location right after taking the photo
      _capturedLocation = await LocationService.getCurrentGeoPoint(context);
      await _uploadImage();
    }
  }

  Future<void> _uploadImage() async {
    if (_beforeImage == null) return;
    if (!CloudinaryService.isConfigured) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context,
            'Cloudinary not configured. Set cloudName and unsignedUploadPreset.',
            'لم يتم إعداد Cloudinary. الرجاء ضبط cloudName و unsignedUploadPreset.'))),
      );
      return;
    }
    setState(() => _isUploading = true);
    final url = await CloudinaryService.uploadImage(_beforeImage!);
    if (!mounted) return;
    setState(() {
      _isUploading = false;
      _beforeImageUrl = url;
    });
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context,
            'Image upload failed. Please try again.',
            'فشل رفع الصورة. الرجاء المحاولة مرة أخرى.'))),
      );
    }
  }

  Future<GeoPoint?> _getLocation() async {
    // Delegate to platform-conditional service
    return await LocationService.getCurrentGeoPoint(context);
  }

  Future<void> _submit() async {
    if (_beforeImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context,
            'Please upload an image first',
            'الرجاء رفع صورة أولًا'))),
      );
      return;
    }
    if (!_formKey.currentState!.validate() || _selectedSupervisorId == null) return;
    setState(() => _isSubmitting = true);
    try {
      final taskService = context.read<TaskService>();
      // Prefer location captured at photo time; otherwise try again now
      final loc = _capturedLocation ?? await _getLocation();
      if (loc == null) {
        // Permission not granted or services disabled; stop submission gracefully
        return;
      }
      final taskId = await taskService.createBeforeTask(
        supervisorId: _selectedSupervisorId!,
        reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
        qrData: _qrData,
        location: loc,
        beforePhotoUrl: _beforeImageUrl,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t(context,
              'Task created: $taskId',
              'تم إنشاء المهمة: $taskId'))),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context, 'Error: $e', 'خطأ: $e'))),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppDataService>();

    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Create Before Task', 'إنشاء مهمة (قبل)'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _pickFromCamera,
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _isUploading
                                ? const Center(child: CircularProgressIndicator())
                                : (_beforeImage != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(_beforeImage!, fit: BoxFit.cover),
                                      )
                                    : (_beforeImageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.network(_beforeImageUrl!, fit: BoxFit.cover),
                                          )
                                        : const Center(child: Icon(Icons.camera_alt, size: 48)))),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      StreamBuilder<List<Supervisor>>(
                        stream: service.getSupervisorsStream(),
                        builder: (context, snapshot) {
                          final supervisors = snapshot.data ?? [];
                          return DropdownButtonFormField<String>(
                            value: _selectedSupervisorId,
                            items: supervisors
                                .map((s) => DropdownMenuItem(
                                      value: s.id,
                                      child: Text(
                                        Localizations.localeOf(context).languageCode.toLowerCase() == 'ar'
                                            ? (s.name_ar.isNotEmpty ? s.name_ar : (s.name_en.isNotEmpty ? s.name_en : s.id))
                                            : (s.name_en.isNotEmpty ? s.name_en : (s.name_ar.isNotEmpty ? s.name_ar : s.id)),
                                      ),
                                    ))
                                .toList(),
                            decoration: InputDecoration(
                              labelText: _t(context, 'Select Supervisor', 'اختر المشرف'),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (v) => setState(() => _selectedSupervisorId = v),
                            validator: (v) => v == null ? _t(context, 'Please select supervisor', 'الرجاء اختيار مشرف') : null,
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _reasonController,
                        decoration: InputDecoration(
                          labelText: _t(context, 'Reason / Task Description (optional)', 'السبب / وصف المهمة (اختياري)'),
                          border: const OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      // QR removed per admin request; still generated silently for storage if needed
                      // const SizedBox.shrink(),

                      // Supervisor-wise summary section
                      const SizedBox(height: 8),
                      Text(
                        _t(context, 'Supervisors Summary', 'ملخص المشرفين'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      StreamBuilder<List<TaskRecord>>(
                        stream: context.read<TaskService>().allTasksStream(),
                        builder: (context, taskSnap) {
                          if (taskSnap.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          final tasks = taskSnap.data ?? const <TaskRecord>[];
                          return StreamBuilder<List<Supervisor>>(
                            stream: context.read<AppDataService>().getSupervisorsStream(),
                            builder: (context, supSnap) {
                              final supervisors = supSnap.data ?? const <Supervisor>[];
                              final supMap = {for (final s in supervisors) s.id: s};

                              // Group tasks by supervisorId
                              final Map<String, List<TaskRecord>> bySup = {};
                              for (final t in tasks) {
                                bySup.putIfAbsent(t.supervisorId, () => []).add(t);
                              }

                              // Build rows for all supervisors that have any tasks (sent/received/pending)
                              final rows = <Map<String, dynamic>>[];
                              bySup.forEach((supId, list) {
                                final totalSent = list.where((e) => (e.beforePhotoUrl ?? '').isNotEmpty).length; // admin sent (before)
                                final totalReceived = list.where((e) => (e.afterPhotoUrl ?? '').isNotEmpty).length; // supervisor replied (after)
                                final totalApproved = list.where((e) => e.status == TaskStatus.complete).length;
                                final pending = list.where((e) => e.status == TaskStatus.pending).length; // pending at supervisor side (My Task)
                                if (totalSent == 0 && totalReceived == 0 && pending == 0 && totalApproved == 0) return; // skip supervisors with no activity

                                rows.add({
                                  'id': supId,
                                  'list': list,
                                  'sent': totalSent,
                                  'received': totalReceived,
                                  'approved': totalApproved,
                                  'pending': pending,
                                });
                              });

                              // Sort by highest pending first, then by name
                              rows.sort((a, b) {
                                final pd = (b['pending'] as int).compareTo(a['pending'] as int);
                                if (pd != 0) return pd;
                                final sA = supMap[a['id']];
                                final sB = supMap[b['id']];
                                final nameA = _t(context,
                                  (sA?.name_en.isNotEmpty == true ? sA!.name_en : (sA?.name_ar ?? a['id'] as String)),
                                  (sA?.name_ar.isNotEmpty == true ? sA!.name_ar : (sA?.name_en ?? a['id'] as String)),
                                );
                                final nameB = _t(context,
                                  (sB?.name_en.isNotEmpty == true ? sB!.name_en : (sB?.name_ar ?? b['id'] as String)),
                                  (sB?.name_ar.isNotEmpty == true ? sB!.name_ar : (sB?.name_en ?? b['id'] as String)),
                                );
                                return nameA.compareTo(nameB);
                              });

                              final items = rows.map((row) {
                                final supId = row['id'] as String;
                                final totalSent = row['sent'] as int;
                                final totalReceived = row['received'] as int; // kept for potential future use
                                final totalApproved = (row['approved'] as int);
                                final pending = row['pending'] as int;
                                final s = supMap[supId];
                                final name = _t(
                                  context,
                                  (s?.name_en.isNotEmpty == true ? s!.name_en : (s?.name_ar ?? supId)),
                                  (s?.name_ar.isNotEmpty == true ? s!.name_ar : (s?.name_en ?? supId)),
                                );

                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Wrap(
                                      spacing: 8,
                                      children: [
                                        Chip(
                                          label: Text(
                                            _t(context, 'Sent: $totalSent', 'مرسلة: $totalSent'),
                                            style: TextStyle(color: Colors.orange.shade800),
                                          ),
                                          backgroundColor: Colors.orange.shade50,
                                        ),
                                        Chip(
                                          label: Text(
                                            _t(context, 'Solved: $totalApproved', 'تم الحل: $totalApproved'),
                                            style: TextStyle(color: Colors.green.shade800),
                                          ),
                                          backgroundColor: Colors.green.shade50,
                                        ),
                                        Chip(
                                          label: Text(
                                            _t(context, 'Pending: $pending', 'قيد الانتظار: $pending'),
                                            style: TextStyle(color: Colors.red.shade800),
                                          ),
                                          backgroundColor: Colors.red.shade50,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList();

                              if (items.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text(
                                    _t(context, 'No pending approvals. Great job!', 'لا توجد موافقات قيد الانتظار. عمل رائع!'),
                                    style: const TextStyle(color: Colors.green),
                                  ),
                                );
                              }

                              return Column(children: items);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.cloud_upload),
                label: Text(_isSubmitting
                    ? _t(context, 'Uploading...', 'جاري الرفع...')
                    : _t(context, 'Upload Before Photo', 'رفع صورة (قبل)')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
