// lib/models/enriched_supervisor.dart
import 'supervisor.dart';
import 'area_profile.dart';

class EnrichedSupervisor {
  final Supervisor supervisor;
  final AreaProfile area; // <-- 'areaName' ke bajaye poora AreaProfile

  EnrichedSupervisor({required this.supervisor, required this.area});
}
