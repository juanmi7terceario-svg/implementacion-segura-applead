enum UserRole { client, adminOperativo, adminTecnico }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.firstName,
    required this.avatarUrl,
    required this.birthDate,
    required this.themeMode,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final String firstName;
  final String avatarUrl;
  final DateTime birthDate;
  final String themeMode;
  final UserRole role;

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      firstName: (map['displayName'] as String? ?? '').split(' ').first,
      avatarUrl: map['avatarUrl'] as String? ?? '',
      birthDate: DateTime.tryParse(map['birthDate'] as String? ?? '') ?? DateTime(1950),
      themeMode: map['themeMode'] as String? ?? 'system',
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.client,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'firstName': firstName,
      'avatarUrl': avatarUrl,
      'birthDate': birthDate.toIso8601String(),
      'themeMode': themeMode,
      'role': role.name,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}
