// lib/models/area_profile.dart
class AreaProfile {
  final String id;
  final String name_en;
  final String name_ar;

  AreaProfile({required this.id, required this.name_en, required this.name_ar});

  factory AreaProfile.fromJson(Map<String, dynamic> data, String documentId) {
    return AreaProfile(
      id: documentId,
      name_en: data['name_en'] ?? 'Unknown Area',
      name_ar: data['name_ar'] ?? 'منطقة غير معروفة',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_en': name_en,
      'name_ar': name_ar,
    };
  }
}
