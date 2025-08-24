import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_record.dart';
import '../../services/task_service.dart';
import '../../services/app_data_service.dart';

class TaskReviewScreen extends StatelessWidget {
  const TaskReviewScreen({super.key});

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
      case TaskStatus.complete:
        return _t(context, 'Complete', 'مكتملة');
      case TaskStatus.rejected:
        return _t(context, 'Rejected', 'مرفوضة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskService = context.read<TaskService>();
    final isArabic = Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Review After Photos', 'مراجعة صور (بعد)'))),
      body: StreamBuilder<List<TaskRecord>>(
        stream: taskService.awaitingReviewTasksStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Filter out any tasks that don't yet have a non-empty afterPhotoUrl to avoid blink/disappear
          final tasks = (snap.data ?? [])
              .where((t) => (t.afterPhotoUrl != null && t.afterPhotoUrl!.isNotEmpty))
              .toList(growable: false);
          if (tasks.isEmpty) {
            return Center(child: Text(_t(context, 'No tasks awaiting review', 'لا توجد مهام بانتظار المراجعة')));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final t = tasks[i];
              return Card(
                key: ValueKey(t.id),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _t(context, 'Reason', 'السبب') + ': ' +
                                  ((t.reason?.trim().isNotEmpty == true)
                                      ? t.reason!.trim()
                                      : _t(context, 'No reason provided', 'لا يوجد سبب')),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(_statusLabel(context, t.status), style: const TextStyle(color: Colors.orange)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder<String>(
                        future: context.read<AppDataService>().getSupervisorNameLocalized(
                              t.supervisorId,
                              arabic: isArabic,
                            ),
                        builder: (context, snapName) {
                          final name = (snapName.data ?? '').trim();
                          final label = name.isNotEmpty ? name : t.supervisorId;
                          return Text(
                            _t(context, 'Supervisor', 'المشرف') + ': ' + label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      if (t.beforePhotoUrl != null && t.beforePhotoUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AspectRatio(
                            aspectRatio: 16/9,
                            child: Image.network(
                              t.beforePhotoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(child: Text(_t(context, 'Before photo failed to load', 'فشل تحميل صورة (قبل)'))),
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(child: Text(_t(context, 'No Before Photo', 'لا توجد صورة (قبل)'))),
                        ),
                      const SizedBox(height: 8),
                      if (t.afterPhotoUrl != null && t.afterPhotoUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AspectRatio(
                            aspectRatio: 16/9,
                            child: Image.network(
                              t.afterPhotoUrl!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              errorBuilder: (_, __, ___) => Center(child: Text(_t(context, 'After photo failed to load', 'فشل تحميل صورة (بعد)'))),
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 140,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(child: Text(_t(context, 'No After Photo', 'لا توجد صورة (بعد)'))),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: Text(_t(context, 'Reject', 'رفض')),
                              onPressed: () async {
                                await taskService.rejectTask(t.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t(context, 'Task rejected', 'تم رفض المهمة'))));
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check),
                              label: Text(_t(context, 'Accept', 'قبول')),
                              onPressed: () async {
                                await taskService.approveTask(t.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t(context, 'Task approved', 'تم اعتماد المهمة'))));
                                }
                              },
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
