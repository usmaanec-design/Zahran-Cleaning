// lib/models/supervisor.dart
class Supervisor {
  final String id;
  final String name_en; // <-- Isay 'name' se 'name_en' kiya
  final String name_ar; // <-- Yeh nayi field add ki
  final String email;
  final String role;
  final String areaId;

  Supervisor({
    required this.id,
    required this.name_en,
    required this.name_ar,
    required this.email,
    required this.role,
    required this.areaId,
  });

  factory Supervisor.fromJson(Map<String, dynamic> data, String documentId) {
    return Supervisor(
      id: documentId,
      name_en: data['name_en'] ?? '', // <-- Yahan Firebase wala naam istemal kiya
      name_ar: data['name_ar'] ?? '', // <-- Yahan Firebase wala naam istemal kiya
      email: data['email'] ?? '',
      role: data['role'] ?? 'supervisor',
      areaId: data['areaId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_en': name_en,
      'name_ar': name_ar,
      'email': email,
      'role': role,
      'areaId': areaId,
    };
  }
}
