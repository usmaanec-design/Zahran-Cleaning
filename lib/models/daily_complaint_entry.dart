import 'package:intl/intl.dart';
import 'complaint.dart';

class DailyComplaintEntry {
  final String id;
  final ComplaintType type;
  final DateTime date;
  final String area;
  final String supervisorId;
  final int totalReceived;
  final int totalSolved;

  DailyComplaintEntry({
    required this.id,
    required this.type,
    required this.date,
    required this.area,
    required this.supervisorId,
    required this.totalReceived,
    required this.totalSolved,
  });

  int get pending => totalReceived - totalSolved;

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'date': date.toIso8601String(),
      'area': area,
      'supervisorId': supervisorId,
      'totalReceived': totalReceived,
      'totalSolved': totalSolved,
    };
  }

  factory DailyComplaintEntry.fromJson(
    Map<String, dynamic> json,
    String docId,
  ) {
    return DailyComplaintEntry(
      id: docId,
      type: ComplaintType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ComplaintType.Amana,
      ),
      date: DateTime.parse(json['date'] as String),
      area: json['area'] as String? ?? '',
      supervisorId: json['supervisorId'] as String? ?? '',
      totalReceived: json['totalReceived'] as int? ?? 0,
      totalSolved: json['totalSolved'] as int? ?? 0,
    );
  }

  @override
  String toString() {
    return 'DailyComplaintEntry(id: $id, type: $type, date: ${DateFormat.yMMMd().format(date)}, area: $area, received: $totalReceived, solved: $totalSolved)';
  }
}
