import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:verbos_app/core/auth/models/access_grant.dart';
import 'package:verbos_app/core/auth/models/course_history.dart';
import 'package:verbos_app/core/auth/models/user_profile.dart';
import 'package:verbos_app/core/auth/models/user_role.dart';
import 'package:verbos_app/core/auth/services/auth_service.dart';
import 'package:verbos_app/core/auth/services/course_history_repository.dart';
import 'package:verbos_app/core/auth/services/user_repository.dart';
import 'package:verbos_app/core/auth/state/auth_state.dart';
import 'package:verbos_app/core/auth/widgets/auth_gate.dart';

void main() {
  testWidgets('Enter submits login and password visibility can toggle', (
    tester,
  ) async {
    final authService = _FakeAuthService(
      signInUser: const AuthUser(
        uid: 'student',
        email: 'student@example.com',
        displayName: 'Student',
      ),
    );
    final auth = _authState(authService);
    await auth.initialize();

    await tester.pumpWidget(_app(auth));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'password',
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isFalse,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(authService.signInCalls, 1);
    expect(auth.isAuthenticated, isTrue);
  });

  testWidgets('Failed login keeps email', (tester) async {
    final authService = _FakeAuthService(
      signInError: const AuthException('Credenciales incorrectas'),
    );
    final auth = _authState(authService);
    await auth.initialize();

    await tester.pumpWidget(_app(auth));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'wrong-password',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(authService.signInCalls, 1);
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Correo electrónico'),
          )
          .controller!
          .text,
      'student@example.com',
    );
    expect(find.text('Credenciales incorrectas'), findsOneWidget);
  });

  testWidgets('Firestore failure keeps email', (tester) async {
    final authService = _FakeAuthService(
      signInUser: const AuthUser(
        uid: 'student',
        email: 'student@example.com',
        displayName: 'Student',
      ),
    );
    final auth = AuthState(
      authService: authService,
      userRepository: _FakeUserRepository(
        loadError: FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Missing or insufficient permissions.',
        ),
      ),
      accessGrantRepository: _FakeAccessGrantRepository(),
      courseHistoryRepository: _FakeCourseHistoryRepository(),
    );
    await auth.initialize();

    await tester.pumpWidget(_app(auth));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'password',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(authService.signInCalls, 1);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.lastAttemptEmail, 'student@example.com');
    expect(find.textContaining('permission denied'), findsNothing);
  });

  testWidgets('Rebuilt login restores last email', (tester) async {
    final authService = _FakeAuthService(
      signInError: const AuthException('Credenciales incorrectas'),
    );
    final auth = _authState(authService);
    await auth.initialize();

    await tester.pumpWidget(_app(auth));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'wrong-password',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(auth));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Correo electrónico'),
          )
          .controller!
          .text,
      'student@example.com',
    );
  });
}

AuthState _authState(_FakeAuthService authService) {
  return AuthState(
    authService: authService,
    userRepository: _FakeUserRepository(),
    accessGrantRepository: _FakeAccessGrantRepository(),
    courseHistoryRepository: _FakeCourseHistoryRepository(),
  );
}

Widget _app(AuthState auth) {
  return ChangeNotifierProvider.value(
    value: auth,
    child: const MaterialApp(
      home: AuthGate(child: Scaffold(body: Text('Contenido'))),
    ),
  );
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.signInUser, this.signInError});

  final AuthUser? signInUser;
  final AuthException? signInError;
  int signInCalls = 0;

  @override
  Stream<AuthUser?> authStateChanges() => Stream<AuthUser?>.value(null);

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
    signInCalls++;
    if (signInError != null) throw signInError!;
    return signInUser!;
  }

  @override
  Future<void> signOut() async {}
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository({this.loadError});

  final FirebaseException? loadError;

  @override
  Future<void> createProfile(UserProfile profile) async {}

  @override
  Future<List<UserProfile>> loadProfiles() async => [];

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    if (loadError != null) throw loadError!;
    final now = DateTime.now();
    return UserProfile(
      uid: uid,
      email: 'student@example.com',
      displayName: 'Student',
      roles: {UserRole.student},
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
  Future<AccessGrant?> loadAccessGrant(String uid) async =>
      const AccessGrant.empty();
}

class _FakeCourseHistoryRepository implements CourseHistoryRepository {
  @override
  Future<CourseHistory?> loadHistory(String uid) async =>
      const CourseHistory.empty();

  @override
  Future<void> saveHistory(String uid, CourseHistory history) async {}
}
