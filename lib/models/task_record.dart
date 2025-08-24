import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskStatus {
  pending,
  awaitingReview,
  complete,
  rejected,
}

TaskStatus taskStatusFromString(String value) {
  switch (value) {
    case 'pending':
      return TaskStatus.pending;
    case 'awaiting_review':
      return TaskStatus.awaitingReview;
    case 'awaitingReview': // legacy value saved earlier
      return TaskStatus.awaitingReview;
    case 'complete':
      return TaskStatus.complete;
    case 'rejected':
      return TaskStatus.rejected;
    default:
      return TaskStatus.pending;
  }
}

String taskStatusToString(TaskStatus status) {
  switch (status) {
    case TaskStatus.pending:
      return 'pending';
    case TaskStatus.awaitingReview:
      return 'awaiting_review';
    case TaskStatus.complete:
      return 'complete';
    case TaskStatus.rejected:
      return 'rejected';
  }
}

class TaskRecord {
  final String id;
  final String adminId;
  final String supervisorId;
  final String? reason;
  final String qrData;
  final GeoPoint? location;
  final GeoPoint? afterLocation;
  final DateTime dateTime;
  final String? beforePhotoUrl;
  final String? afterPhotoUrl;
  final TaskStatus status;
  final DateTime? lastUpdatedAt;
  final int attempts;
  final String areaId;

  TaskRecord({
    required this.id,
    required this.adminId,
    required this.supervisorId,
    this.reason,
    required this.qrData,
    required this.location,
    this.afterLocation,
    required this.dateTime,
    required this.beforePhotoUrl,
    required this.afterPhotoUrl,
    required this.status,
    required this.lastUpdatedAt,
    required this.attempts,
    required this.areaId,
  });

  factory TaskRecord.fromJson(Map<String, dynamic> data, String id) {
    return TaskRecord(
      id: id,
      adminId: data['adminId'] ?? '',
      supervisorId: data['supervisorId'] ?? '',
      reason: data['reason'],
      qrData: data['qrData'] ?? '',
      location: data['location'],
      afterLocation: data['afterLocation'],
      dateTime: (data['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      beforePhotoUrl: data['beforePhotoUrl'],
      afterPhotoUrl: data['afterPhotoUrl'],
      status: taskStatusFromString(data['status'] ?? 'pending'),
      lastUpdatedAt:
          (data['lastUpdatedAt'] as Timestamp?)?.toDate(),
      attempts: (data['attempts'] ?? 0) is int
          ? data['attempts']
          : int.tryParse('${data['attempts']}') ?? 0,
      areaId: data['areaId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adminId': adminId,
      'supervisorId': supervisorId,
      'reason': reason,
      'qrData': qrData,
      'location': location,
      'afterLocation': afterLocation,
      'dateTime': Timestamp.fromDate(dateTime),
      'beforePhotoUrl': beforePhotoUrl,
      'afterPhotoUrl': afterPhotoUrl,
      'status': taskStatusToString(status),
      'lastUpdatedAt': lastUpdatedAt != null
          ? Timestamp.fromDate(lastUpdatedAt!)
          : null,
      'attempts': attempts,
      'areaId': areaId,
    }..removeWhere((key, value) => value == null);
  }
}
