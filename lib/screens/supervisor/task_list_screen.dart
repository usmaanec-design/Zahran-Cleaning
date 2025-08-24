import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_record.dart';
import '../../services/task_service.dart';
import '../../services/user_provider.dart';
import 'task_detail_screen.dart';

class SupervisorTaskListScreen extends StatefulWidget {
  const SupervisorTaskListScreen({super.key});

  @override
  State<SupervisorTaskListScreen> createState() => _SupervisorTaskListScreenState();
}

class _SupervisorTaskListScreenState extends State<SupervisorTaskListScreen> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  bool _initialEventSkipped = false;
  String? _lastNotifiedTaskId;

  // Runtime i18n helper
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

  List<String> _supervisorIds(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final up = Provider.of<UserProvider>(context, listen: false);
    final profileId = up.userId ?? '';
    return {uid, profileId}.where((e) => e.isNotEmpty).toList();
  }

  @override
  void initState() {
    super.initState();
    // Delay until context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupNotificationListener());
  }

  void _setupNotificationListener() {
    final supIds = _supervisorIds(context);
    if (supIds.isEmpty) return;
    // Listen for new pending tasks assigned to this supervisor (any of the IDs)
    final pendingStr = taskStatusToString(TaskStatus.pending);
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('tasks')
        .where('supervisorId', whereIn: supIds)
        .where('status', isEqualTo: pendingStr)
        .orderBy('lastUpdatedAt', descending: true)
        .limit(5);

    _sub?.cancel();
    _sub = q.snapshots().listen((snap) {
      if (!_initialEventSkipped) {
        // Skip the very first batch so we don't notify for existing tasks
        _initialEventSkipped = true;
        return;
      }
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final doc = change.doc;
          final id = doc.id;
          if (_lastNotifiedTaskId == id) continue;
          _lastNotifiedTaskId = id;
          final data = doc.data();
          final reason = ((data ?? const <String, dynamic>{})['reason'] ?? '').toString();
          final langAr = Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';
          final msg = langAr
              ? 'تم استلام شكوى جديدة' + (reason.isNotEmpty ? ': $reason' : '')
              : 'New complaint received' + (reason.isNotEmpty ? ': $reason' : '');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskService = context.read<TaskService>();
    final supIds = _supervisorIds(context);

    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'My Tasks', 'مهامي'))),
      body: StreamBuilder<List<TaskRecord>>(
        stream: taskService.supervisorTasksStreamForAny(
          supIds,
          statuses: [TaskStatus.pending, TaskStatus.rejected, TaskStatus.awaitingReview],
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final tasks = snapshot.data ?? [];
          if (tasks.isEmpty) {
            return Center(child: Text(_t(context, 'No tasks assigned', 'لا توجد مهام مكلَّفة')));
          }
          return ListView.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, index) {
              final t = tasks[index];
              return ListTile(
                leading: t.beforePhotoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(t.beforePhotoUrl!, width: 56, height: 56, fit: BoxFit.cover),
                      )
                    : const Icon(Icons.image_not_supported),
                title: Text(
                  (t.reason?.trim().isNotEmpty == true)
                      ? t.reason!.trim()
                      : _t(context, 'No reason provided', 'لا يوجد سبب'),
                ),
                subtitle: Text(
                  _t(context, 'Status', 'الحالة') + ': ' + _statusLabel(context, t.status) + ' • ' + t.dateTime.toLocal().toString(),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SupervisorTaskDetailScreen(task: t),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
