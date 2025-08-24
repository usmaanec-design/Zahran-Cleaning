import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:zahrancleaning/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

import '../../models/task_record.dart';
import '../../services/task_service.dart';
import '../../services/user_provider.dart';

class SupervisorTaskDetailScreen extends StatefulWidget {
  final TaskRecord task;
  const SupervisorTaskDetailScreen({super.key, required this.task});

  @override
  State<SupervisorTaskDetailScreen> createState() => _SupervisorTaskDetailScreenState();
}

class _SupervisorTaskDetailScreenState extends State<SupervisorTaskDetailScreen> {
  Uint8List? _afterBytes;
  GeoPoint? _afterLocation; // captured at time of photo
  bool _submitting = false;

  String _t(BuildContext context, String en, String ar) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return code == 'ar' ? ar : en;
  }

  String _statusLabel(BuildContext context, TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return _t(context, 'Pending', 'قيد التنفيذ');
      case TaskStatus.awaitingReview:
        return _t(context, 'Awaiting Review', 'بانتظار المراجعة');
      case TaskStatus.rejected:
        return _t(context, 'Rejected', 'مرفوضة');
      case TaskStatus.complete:
        return _t(context, 'Complete', 'مكتملة');
      default:
        return _t(context, 'Unknown', 'غير معروف');
    }
  }

  // Combine auth UID, persisted profileId, and this task's supervisorId so
  // summary counts include all tasks for this supervisor across ID variants.
  List<String> _supervisorIds(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final up = Provider.of<UserProvider>(context, listen: false);
    final profileId = up.userId ?? '';
    return {uid, profileId, widget.task.supervisorId}
        .where((e) => e.trim().isNotEmpty)
        .toList();
  }

  Future<void> _openMap() async {
    final loc = widget.task.location;
    if (loc == null) return;
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${loc.latitude},${loc.longitude}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context, 'Could not open map', 'تعذّر فتح الخريطة'))),
      );
    }
  }

  Future<void> _pickAfterPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (file != null) {
      final bytes = await file.readAsBytes();
      // capture live location as close to capture time as possible
      final loc = await LocationService.getCurrentGeoPoint(context);
      setState(() {
        _afterBytes = bytes;
        _afterLocation = loc;
      });
    }
  }

  Future<void> _pickAfterFromGallery() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null) {
      final bytes = await file.readAsBytes();
      final loc = await LocationService.getCurrentGeoPoint(context);
      setState(() {
        _afterBytes = bytes;
        _afterLocation = loc;
      });
    }
  }

  Future<void> _shareBeforePhoto() async {
    final url = widget.task.beforePhotoUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context, 'No before photo to share', 'لا توجد صورة (قبل) للمشاركة'))),
      );
      return;
    }
    try {
      final loc = widget.task.location;
      final mapsLink = (loc != null)
          ? 'https://www.google.com/maps/search/?api=1&query=${loc.latitude},${loc.longitude}'
          : _t(context, 'No location', 'لا يوجد موقع');
      final reason = (widget.task.reason?.trim().isNotEmpty == true)
          ? widget.task.reason!.trim()
          : _t(context, 'No reason provided', 'لا يوجد سبب');
      final text = '${_t(context, 'Task before photo', 'صورة قبل المهمة')}'
          '\n${_t(context, 'Reason', 'السبب')}: $reason'
          '\n${_t(context, 'Location', 'الموقع')}: $mapsLink';

      // On web: share text+URL (file sharing not widely supported)
      if (kIsWeb) {
        await Share.share('$text\n$url');
        return;
      }

      // On mobile: download and share the image file with text
      final resp = await http.get(Uri.parse(url));
      if (resp.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t(context, 'Failed to download image', 'فشل تنزيل الصورة'))),
        );
        return;
      }
      final bytes = resp.bodyBytes;
      final x = XFile.fromData(bytes, name: 'before_${widget.task.id}.jpg', mimeType: 'image/jpeg');
      await Share.shareXFiles([x], text: text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context, 'Error: $e', 'خطأ: $e'))),
      );
    }
  }

  Future<void> _submit() async {
    if (_afterBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t(context, 'Please capture After photo', 'الرجاء التقاط صورة (بعد)'))),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<TaskService>().submitAfterPhoto(
            taskId: widget.task.id,
            imageBytes: _afterBytes!,
            afterLocation: _afterLocation ?? await LocationService.getCurrentGeoPoint(context),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t(context, 'Submitted for review', 'تم الإرسال للمراجعة'))),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t(context, 'Error: $e', 'خطأ: $e'))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.task;
    final canSubmit = t.status == TaskStatus.pending || t.status == TaskStatus.rejected;
    final taskService = context.read<TaskService>();
    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Task Detail', 'تفاصيل المهمة'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (t.beforePhotoUrl != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    t.beforePhotoUrl!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: _shareBeforePhoto,
                    icon: const Icon(Icons.share),
                    label: Text(_t(context, 'Share', 'مشاركة')),
                  ),
                ),
              ],
            )
          else
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(_t(context, 'No Before Photo', 'لا توجد صورة (قبل)'))),
            ),
          const SizedBox(height: 12),
          Text(
            _t(context, 'Reason', 'السبب') + ': ' +
                ((t.reason?.trim().isNotEmpty == true) ? t.reason!.trim() : _t(context, 'No reason provided', 'لا يوجد سبب')),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          // Hide QR per request
          // Text(_t(context, 'QR', 'QR') + ': ${t.qrData}'),
          // const SizedBox(height: 8),
          Text(
            _t(context, 'Admin sent on', 'تم الإرسال من الإدارة بتاريخ') + ': ' +
                DateFormat('yyyy-MM-dd h:mm a', Localizations.localeOf(context).toLanguageTag())
                    .format(t.dateTime.toLocal()),
            style: const TextStyle(color: Colors.black87),
          ),
          const SizedBox(height: 8),
          if (t.location != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _openMap,
                child: Text(_t(context, 'View on map', 'عرض على الخريطة')),
              ),
            )
          else
            Text(_t(context, 'Location: --', 'الموقع: --')),
          const SizedBox(height: 8),
          Text(_t(context, 'Status', 'الحالة') + ': ' + _statusLabel(context, t.status)),
          const SizedBox(height: 12),
          // Per-supervisor summary (same as admin summary, but only for this supervisor)
          StreamBuilder<List<TaskRecord>>(
            stream: taskService.supervisorTasksStreamForAny(_supervisorIds(context)),
            builder: (context, snap) {
              final list = snap.data ?? const <TaskRecord>[];
              final totalSent = list.where((e) => (e.beforePhotoUrl != null && e.beforePhotoUrl!.isNotEmpty)).length; // Admin sent
              final totalSolved = list.where((e) => (e.afterPhotoUrl != null && e.afterPhotoUrl!.isNotEmpty)).length; // Supervisor sent
              final totalPending = list.where((e) =>
                    (e.beforePhotoUrl != null && e.beforePhotoUrl!.isNotEmpty) &&
                    (e.afterPhotoUrl == null || e.afterPhotoUrl!.isEmpty)
                  ).length; // Admin sent but supervisor not yet
              return Wrap(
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
                      _t(context, 'Solved: $totalSolved', 'تم الحل: $totalSolved'),
                      style: TextStyle(color: Colors.green.shade800),
                    ),
                    backgroundColor: Colors.green.shade50,
                  ),
                  Chip(
                    label: Text(
                      _t(context, 'Pending: $totalPending', 'قيد الانتظار: $totalPending'),
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                    backgroundColor: Colors.red.shade50,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          if (canSubmit) ...[
            Text(_t(context, 'Capture After Photo', 'التقاط صورة (بعد)'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickAfterPhoto,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _afterBytes == null
                    ? const Center(child: Icon(Icons.camera_alt, size: 40))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(_afterBytes!, fit: BoxFit.cover),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickAfterPhoto,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(_t(context, 'Capture', 'التقاط')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickAfterFromGallery,
                    icon: const Icon(Icons.upload_file),
                    label: Text(_t(context, 'Upload', 'رفع')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(_submitting ? _t(context, 'Submitting...', 'جاري الإرسال...') : _t(context, 'Submit After Photo', 'إرسال صورة (بعد)')),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                t.status == TaskStatus.awaitingReview
                    ? _t(context, 'After photo submitted. Awaiting admin review.', 'تم إرسال صورة (بعد). بانتظار مراجعة الإدارة.')
                    : _t(context, 'Task completed.', 'المهمة مكتملة.'),
                style: const TextStyle(color: Colors.black87),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
