/// Authenticated pharmacy user profile (`OWNER` or `STAFF`).
class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
  });

  final String uid;
  final String name;
  final String email;

  /// Uppercase role string: `'OWNER'` or `'STAFF'`.
  final String role;
  final bool isActive;

  bool get isOwner => role == 'OWNER';
  bool get isStaff => role == 'STAFF';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
    bool? isActive,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'isActive': isActive,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserModel(
      uid: (map['uid'] as String?) ?? id ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      role: ((map['role'] as String?) ?? 'STAFF').toUpperCase(),
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}
