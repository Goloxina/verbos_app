enum UserRole {
  admin,
  superuser,
  student,
}

extension UserRoleParser on UserRole {
  String get firestoreValue => name;

  static UserRole? fromFirestore(Object? value) {
    if (value is! String) return null;
    return UserRole.values.where((role) => role.name == value).firstOrNull;
  }
}
