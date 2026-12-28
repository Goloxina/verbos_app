// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:verbos_app/app/verbos_app.dart';
import 'package:verbos_app/core/auth/models/access_grant.dart';
import 'package:verbos_app/core/auth/models/course_history.dart';
import 'package:verbos_app/core/auth/models/user_profile.dart';
import 'package:verbos_app/core/auth/models/user_role.dart';
import 'package:verbos_app/core/auth/services/auth_service.dart';
import 'package:verbos_app/core/auth/services/course_history_repository.dart';
import 'package:verbos_app/core/auth/services/user_repository.dart';
import 'package:verbos_app/core/auth/state/auth_state.dart';
import 'package:verbos_app/core/state/app_state.dart';

void main() {
  testWidgets('Signed-out users must log in', (WidgetTester tester) async {
    final authState = AuthState(
      authService: _FakeAuthService(authUser: null),
      userRepository: _FakeUserRepository(role: UserRole.student),
      accessGrantRepository: _FakeAccessGrantRepository(),
      courseHistoryRepository: _FakeCourseHistoryRepository(),
    );
    await authState.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
          ChangeNotifierProvider.value(value: authState),
        ],
        child: const VerbosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsWidgets);
    expect(find.text('Cursos'), findsNothing);
  });

  testWidgets('Students cannot see administration', (
    WidgetTester tester,
  ) async {
    final authState = AuthState(
      authService: _FakeAuthService(
        authUser: const AuthUser(
          uid: 'student',
          email: 'student@example.com',
          displayName: 'Student',
        ),
      ),
      userRepository: _FakeUserRepository(role: UserRole.student),
      accessGrantRepository: _FakeAccessGrantRepository(),
      courseHistoryRepository: _FakeCourseHistoryRepository(),
    );
    await authState.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
          ChangeNotifierProvider.value(value: authState),
        ],
        child: const VerbosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verbos ES'), findsOneWidget);
    expect(find.text('Cursos'), findsOneWidget);
    expect(find.text('Ver y realizar cursos publicados'), findsOneWidget);

    expect(find.text('Administración', skipOffstage: false), findsNothing);
    expect(find.text('Biblioteca', skipOffstage: false), findsNothing);
  });

  test('Login completes even when auth stream is empty', () async {
    final authState = AuthState(
      authService: _FakeAuthService(
        authUser: null,
        signInUser: const AuthUser(
          uid: 'student',
          email: 'student@example.com',
          displayName: 'Student',
        ),
      ),
      userRepository: _FakeUserRepository(role: UserRole.student),
      accessGrantRepository: _FakeAccessGrantRepository(),
      courseHistoryRepository: _FakeCourseHistoryRepository(),
    );
    await authState.initialize();

    await authState.signIn(email: 'student@example.com', password: 'password');

    expect(authState.isAuthenticated, isTrue);
  });
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({required this.authUser, this.signInUser});

  final AuthUser? authUser;
  final AuthUser? signInUser;

  @override
  Stream<AuthUser?> authStateChanges() {
    if (signInUser != null) return const Stream<AuthUser?>.empty();
    return Stream<AuthUser?>.value(authUser);
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (signInUser == null) throw UnimplementedError();
    return signInUser!;
  }

  @override
  Future<void> signOut() async {}
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository({required this.role});

  final UserRole role;

  @override
  Future<void> createProfile(UserProfile profile) async {}

  @override
  Future<List<UserProfile>> loadProfiles() async => [];

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final now = DateTime.now();
    return UserProfile(
      uid: uid,
      email: 'user@example.com',
      displayName: 'User',
      roles: {role},
      permissionOverrides: const {},
      status: 'active',
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {}
}

class _FakeAccessGrantRepository implements AccessGrantRepository {
  @override
  Future<AccessGrant?> loadAccessGrant(String uid) async {
    return const AccessGrant.empty();
  }
}

class _FakeCourseHistoryRepository implements CourseHistoryRepository {
  @override
  Future<CourseHistory?> loadHistory(String uid) async =>
      const CourseHistory.empty();

  @override
  Future<void> saveHistory(String uid, CourseHistory history) async {}
}
