class Supervisor {
  final String id;
  final String name_en;
  final String name_ar;
  final String email;
  final String role;
  final String areaId;

  Supervisor({
    required this.id,
    this.name_en = '',
    this.name_ar = '',
    this.email = '',
    this.role = 'supervisor',
    this.areaId = '',
  });

  factory Supervisor.fromJson(Map<String, dynamic> data, String documentId) {
    return Supervisor(
      id: documentId,
      name_en: data['name_en'] ?? data['name'] ?? '',
      name_ar: data['name_ar'] ?? '',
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
