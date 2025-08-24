import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/task_record.dart';
import '../firebase_options.dart';
import 'cloudinary_service.dart';

class TaskService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late final FirebaseStorage _storage = FirebaseStorage.instanceFor(
    bucket: DefaultFirebaseOptions.currentPlatform.storageBucket,
  );
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Create a new task with a Before photo
  Future<String> createBeforeTask({
    required String supervisorId,
    String? reason,
    required String qrData,
    required GeoPoint location,
    Uint8List? imageBytes,
    String? beforePhotoUrl,
    String? areaId,
  }) async {
    final adminId = _auth.currentUser?.uid ?? 'admin';

    // Create preliminary task document
    final docRef = _db.collection('tasks').doc();
    final task = TaskRecord(
      id: docRef.id,
      adminId: adminId,
      supervisorId: supervisorId,
      reason: (reason != null && reason.trim().isNotEmpty) ? reason.trim() : null,
      qrData: qrData,
      location: location,
      dateTime: DateTime.now(),
      beforePhotoUrl: beforePhotoUrl,
      afterPhotoUrl: null,
      status: TaskStatus.pending,
      lastUpdatedAt: DateTime.now(),
      attempts: 0,
      areaId: areaId ?? '',
    );

    await docRef.set(task.toJson());

    try {
      if (beforePhotoUrl != null && beforePhotoUrl.isNotEmpty) {
        // Cloudinary URL already available; just update the document
        await docRef.update({
          'beforePhotoUrl': beforePhotoUrl,
          'lastUpdatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Fallback: upload image bytes to Firebase Storage if provided
        if (imageBytes == null || imageBytes.isEmpty) {
          throw Exception('No image provided for upload.');
        }
        
        final storageRef = _storage.ref().child('tasks/${docRef.id}/before.jpg');
        if (kDebugMode) {
          debugPrint('🔐 Auth user: uid=${_auth.currentUser?.uid}, email=${_auth.currentUser?.email}');
          debugPrint('🪣 Bucket: ${storageRef.bucket}');
          debugPrint('📄 Path: ${storageRef.fullPath}');
          debugPrint('📦 Image bytes length: ${imageBytes.length}');
        }
        final snapshot = await storageRef.putData(
          imageBytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        if (kDebugMode) {
          debugPrint('✅ Upload complete: ${snapshot.bytesTransferred} bytes to ${snapshot.ref.fullPath}');
        }
        String url;
        int attempts = 0;
        while (true) {
          try {
            url = await snapshot.ref.getDownloadURL();
            break;
          } catch (e) {
            final msg = e.toString();
            if (msg.contains('object-not-found') && attempts < 3) {
              attempts++;
              if (kDebugMode) {
                debugPrint('⏳ getDownloadURL retry $attempts due to object-not-found...');
              }
              await Future.delayed(const Duration(milliseconds: 700));
              continue;
            }
            rethrow;
          }
        }
        if (kDebugMode) {
          debugPrint('🔗 Download URL: $url');
        }
        await docRef.update({
          'beforePhotoUrl': url,
          'lastUpdatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Storage upload error: $e');
        debugPrint('Stack: $st');
      }
      rethrow;
    }

    return docRef.id;
  }

  /// Stream all tasks awaiting admin review. Optional filter by supervisor.
  Stream<List<TaskRecord>> awaitingReviewTasksStream({String? supervisorId}) {
    final awaitingReviewValues = <String>{
      taskStatusToString(TaskStatus.awaitingReview),
      'awaitingReview', // legacy
    }.toList();
    Query<Map<String, dynamic>> q = _db
        .collection('tasks')
        .where('status', whereIn: awaitingReviewValues)
        .orderBy('lastUpdatedAt', descending: true);
    if (supervisorId != null && supervisorId.isNotEmpty) {
      q = q.where('supervisorId', isEqualTo: supervisorId);
    }
    return q.snapshots().map(
      (snap) => snap.docs
          .map((d) => TaskRecord.fromJson(d.data(), d.id))
          .toList(growable: false),
    );
  }

  /// Stream all tasks (for admin aggregation views)
  Stream<List<TaskRecord>> allTasksStream() {
    return _db
        .collection('tasks')
        .orderBy('lastUpdatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskRecord.fromJson(d.data(), d.id))
            .toList(growable: false));
  }

  /// Admin approves an after photo: mark task complete.
  Future<void> approveTask(String taskId) async {
    final docRef = _db.collection('tasks').doc(taskId);
    await docRef.update({
      'status': taskStatusToString(TaskStatus.complete),
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin rejects an after photo: clear afterPhotoUrl and set back to pending.
  Future<void> rejectTask(String taskId) async {
    final docRef = _db.collection('tasks').doc(taskId);
    await docRef.update({
      'afterPhotoUrl': null,
      'status': taskStatusToString(TaskStatus.pending),
      'lastUpdatedAt': FieldValue.serverTimestamp(),
      'attempts': FieldValue.increment(1),
    });
  }

  /// Stream tasks assigned to a supervisor, filtered by status
  Stream<List<TaskRecord>> supervisorTasksStream(String supervisorId, {List<TaskStatus>? statuses}) {
    Query<Map<String, dynamic>> q = _db
        .collection('tasks')
        .where('supervisorId', isEqualTo: supervisorId)
        .orderBy('lastUpdatedAt', descending: true);

    // Firestore cannot filter by enum directly; store status as string in docs via toJson
    if (statuses != null && statuses.isNotEmpty) {
      final statusStr = statuses.map((s) => taskStatusToString(s)).toList();
      q = q.where('status', whereIn: statusStr.length > 10 ? statusStr.sublist(0, 10) : statusStr);
    }

    return q.snapshots().map(
      (snap) => snap.docs
          .map((d) => TaskRecord.fromJson(d.data(), d.id))
          .toList(growable: false),
    );
  }

  /// Stream tasks for ANY of the provided supervisor IDs.
  /// Useful when some tasks used supervisor docId while others used Auth UID.
  Stream<List<TaskRecord>> supervisorTasksStreamForAny(List<String> supervisorIds, {List<TaskStatus>? statuses}) {
    // Remove empties and dedupe
    final ids = supervisorIds.where((e) => e.trim().isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const Stream.empty();

    Query<Map<String, dynamic>> q = _db
        .collection('tasks')
        .where('supervisorId', whereIn: ids.length > 10 ? ids.sublist(0, 10) : ids)
        .orderBy('lastUpdatedAt', descending: true);

    if (statuses != null && statuses.isNotEmpty) {
      final statusStr = statuses.map((s) => taskStatusToString(s)).toList();
      q = q.where('status', whereIn: statusStr.length > 10 ? statusStr.sublist(0, 10) : statusStr);
    }

    return q.snapshots().map(
      (snap) => snap.docs
          .map((d) => TaskRecord.fromJson(d.data(), d.id))
          .toList(growable: false),
    );
  }

  /// Submit After photo for a task and move it to awaiting_review
  Future<void> submitAfterPhoto({
    required String taskId,
    required Uint8List imageBytes,
    GeoPoint? afterLocation,
  }) async {
    final docRef = _db.collection('tasks').doc(taskId);
    try {
      String? url;
      if (CloudinaryService.isConfigured) {
        // Prefer Cloudinary when configured
        url = await CloudinaryService.uploadBytes(imageBytes);
        if (url == null) throw Exception('Cloudinary after-photo upload failed');
      } else {
        // Fallback: Firebase Storage
        final storageRef = _storage.ref().child('tasks/$taskId/after.jpg');
        final snapshot = await storageRef.putData(
          imageBytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        url = await snapshot.ref.getDownloadURL();
      }

      await docRef.update({
        'afterPhotoUrl': url,
        'afterLocation': afterLocation,
        'status': taskStatusToString(TaskStatus.awaitingReview),
        'lastUpdatedAt': FieldValue.serverTimestamp(),
        'attempts': FieldValue.increment(1),
      }..removeWhere((k, v) => v == null));
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ submitAfterPhoto error: $e');
        debugPrint('Stack: $st');
      }
      rethrow;
    }
  }

  /// Diagnostic: write a tiny text file to Storage to verify rules/bucket/auth
  Future<String> testStorageWrite() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref().child('tasks/diagnostic_$now.txt');
    final bytes = utf8.encode('diagnostic ${DateTime.now().toIso8601String()}');
    if (kDebugMode) {
      debugPrint('🔐 Auth user: uid=${_auth.currentUser?.uid}, email=${_auth.currentUser?.email}');
      debugPrint('🪣 Bucket: ${ref.bucket}');
      debugPrint('📄 Path: ${ref.fullPath}');
    }
    final snap = await ref.putData(Uint8List.fromList(bytes), SettableMetadata(contentType: 'text/plain'));
    final url = await snap.ref.getDownloadURL();
    if (kDebugMode) debugPrint('✅ Diagnostic upload URL: $url');
    return url;
  }
}
