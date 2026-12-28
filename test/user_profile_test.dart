import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/core/auth/models/access_grant.dart';
import 'package:verbos_app/core/auth/models/permission.dart';
import 'package:verbos_app/core/auth/models/user_profile.dart';
import 'package:verbos_app/core/auth/models/user_role.dart';

void main() {
  test('admin has every permission', () {
    final profile = _profile(roles: {UserRole.admin});

    expect(profile.can(Permission.coursesManage), isTrue);
    expect(profile.can(Permission.usersManage), isTrue);
    expect(profile.can(Permission.vocabularyManage), isTrue);
  });

  test('superuser can read content but cannot manage courses or users', () {
    final profile = _profile(roles: {UserRole.superuser});

    expect(profile.can(Permission.contentReadAll), isTrue);
    expect(profile.can(Permission.analyticsView), isTrue);
    expect(profile.can(Permission.coursesManage), isFalse);
    expect(profile.can(Permission.usersManage), isFalse);
  });

  test('student can receive a mixed permission override', () {
    final profile = _profile(
      roles: {UserRole.student},
      overrides: {Permission.coursesManage: true},
    );

    expect(profile.can(Permission.coursesManage), isTrue);
    expect(profile.can(Permission.usersManage), isFalse);
  });

  test('suspended accounts cannot use permissions', () {
    final profile = _profile(
      roles: {UserRole.admin},
      status: 'suspended',
    );

    expect(profile.can(Permission.usersManage), isFalse);
  });

  test('owned section remains available forever', () {
    final grant = AccessGrant(
      ownedCourseIds: const {},
      ownedSectionIds: {'section-1'},
      subscriptionExpiresAt: null,
    );

    expect(
      grant.canAccessSection(
        'course-1',
        'section-1',
        false,
        DateTime(2030),
      ),
      isTrue,
    );
  });

  test('subscription access expires at the configured date', () {
    final grant = AccessGrant(
      ownedCourseIds: const {},
      ownedSectionIds: const {},
      subscriptionExpiresAt: DateTime(2030, 1, 2),
    );

    expect(
      grant.canAccessSection(
        'course-1',
        'section-1',
        false,
        DateTime(2030, 1, 1),
      ),
      isTrue,
    );
    expect(
      grant.canAccessSection(
        'course-1',
        'section-1',
        false,
        DateTime(2030, 1, 3),
      ),
      isFalse,
    );
  });
}

UserProfile _profile({
  required Set<UserRole> roles,
  Map<Permission, bool> overrides = const {},
  String status = 'active',
}) {
  final now = DateTime.now();
  return UserProfile(
    uid: 'uid',
    email: 'user@example.com',
    displayName: 'Usuario',
    roles: roles,
    permissionOverrides: overrides,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}
