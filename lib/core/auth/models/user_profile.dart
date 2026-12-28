import 'permission.dart';
import 'user_role.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.roles,
    required this.permissionOverrides,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final Set<UserRole> roles;
  final Map<Permission, bool> permissionOverrides;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive => status == 'active';

  bool hasRole(UserRole role) => roles.contains(role);

  bool can(Permission permission) {
    if (!isActive) return false;

    final override = permissionOverrides[permission];
    if (override != null) return override;

    if (hasRole(UserRole.admin)) return true;
    if (hasRole(UserRole.superuser)) {
      return permission == Permission.contentReadAll ||
          permission == Permission.analyticsView;
    }
    return false;
  }

  UserProfile copyWith({
    String? email,
    String? displayName,
    Set<UserRole>? roles,
    Map<Permission, bool>? permissionOverrides,
    String? status,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      roles: roles ?? this.roles,
      permissionOverrides:
          permissionOverrides ?? this.permissionOverrides,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'roles': roles.map((role) => role.firestoreValue).toList(),
      'permissionOverrides': {
        for (final entry in permissionOverrides.entries)
          entry.key.firestoreValue: entry.value,
      },
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory UserProfile.fromFirestore(
    String uid,
    Map<String, dynamic> data,
  ) {
    final roles = (data['roles'] as List<dynamic>? ?? [])
        .map(UserRoleParser.fromFirestore)
        .whereType<UserRole>()
        .toSet();
    final overrides = <Permission, bool>{};
    final rawOverrides = data['permissionOverrides'];
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        final permission = Permission.fromFirestore(entry.key);
        if (permission != null && entry.value is bool) {
          overrides[permission] = entry.value as bool;
        }
      }
    }

    return UserProfile(
      uid: uid,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      roles: roles,
      permissionOverrides: overrides,
      status: data['status'] as String? ?? 'active',
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value != null && value.toString().contains('Timestamp')) {
      try {
        return (value as dynamic).toDate() as DateTime;
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
