import 'dart:convert';

class AppUser {
  final String id;
  final String name_en;
  final String name_ar;
  final String role;
  final String? area;
  final String? email;

  AppUser({
    required this.id,
    this.name_en = '',
    this.name_ar = '',
    this.role = 'supervisor',
    this.area,
    this.email,
  });

  String get uid => id;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': name_en,
      'name_ar': name_ar,
      'role': role,
      'area': area,
      'email': email,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json, String id) {
    return AppUser(
      id: json['id']?.toString() ?? '',
      name_en: json['name_en']?.toString() ?? json['name']?.toString() ?? '',
      name_ar: json['name_ar']?.toString() ?? '',
      role: json['role']?.toString() ?? 'supervisor',
      area: json['area']?.toString(),
      email: json['email']?.toString(),
    );
  }

  String encodeToString() => jsonEncode(toJson());

  factory AppUser.decodeFromString(String source) {
    final Map<String, dynamic> map = jsonDecode(source) as Map<String, dynamic>;
    return AppUser.fromJson(map, map['id']?.toString() ?? '');
  }

  AppUser copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    String? role,
    String? area,
    String? email,
  }) {
    return AppUser(
      id: id ?? this.id,
      name_en: nameEn ?? this.name_en,
      name_ar: nameAr ?? this.name_ar,
      role: role ?? this.role,
      area: area ?? this.area,
      email: email ?? this.email,
    );
  }

  @override
  String toString() {
    return 'AppUser(id: $id, nameEn: $name_en, nameAr: $name_ar, role: $role, area: $area, email: $email)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AppUser && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
