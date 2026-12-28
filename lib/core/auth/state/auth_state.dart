import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/access_grant.dart';
import '../models/course_history.dart';
import '../models/permission.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import '../services/course_history_repository.dart';
import '../services/user_repository.dart';

enum AuthStatus { initializing, signedOut, loading, authenticated, error }

class AuthState extends ChangeNotifier {
  AuthState({
    required AuthService authService,
    required UserRepository userRepository,
    required AccessGrantRepository accessGrantRepository,
    required CourseHistoryRepository courseHistoryRepository,
  }) : _authService = authService,
       _userRepository = userRepository,
       _accessGrantRepository = accessGrantRepository,
       _courseHistoryRepository = courseHistoryRepository;

  final AuthService _authService;
  final UserRepository _userRepository;
  final AccessGrantRepository _accessGrantRepository;
  final CourseHistoryRepository _courseHistoryRepository;

  StreamSubscription<AuthUser?>? _authSubscription;
  AuthStatus _status = AuthStatus.initializing;
  AuthUser? _authUser;
  UserProfile? _profile;
  AccessGrant _accessGrant = const AccessGrant.empty();
  CourseHistory _courseHistory = const CourseHistory.empty();
  String? _error;
  bool _isSigningIn = false;
  String _lastAttemptEmail = '';

  AuthStatus get status => _status;
  AuthUser? get authUser => _authUser;
  UserProfile? get profile => _profile;
  AccessGrant get accessGrant => _accessGrant;
  CourseHistory get courseHistory => _courseHistory;
  String? get error => _error;
  bool get isSigningIn => _isSigningIn;
  String get lastAttemptEmail => _lastAttemptEmail;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> initialize() async {
    await _authSubscription?.cancel();
    _authSubscription = _authService.authStateChanges().listen(
      _handleAuthUser,
      onError: (Object error) {
        _setError(error.toString());
      },
    );
  }

  Future<void> _handleAuthUser(AuthUser? authUser) async {
    _authUser = authUser;
    _error = null;

    if (authUser == null) {
      _profile = null;
      _accessGrant = const AccessGrant.empty();
      _courseHistory = const CourseHistory.empty();
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }

    _status = AuthStatus.loading;
    notifyListeners();

    try {
      _profile = await _loadProfile(authUser);
      _accessGrant = await _loadAccessGrant(authUser.uid);
      _courseHistory = await _loadCourseHistory(authUser.uid);
      _status = AuthStatus.authenticated;
      notifyListeners();
    } catch (error) {
      _setError(error.toString());
    }
  }

  Future<UserProfile> _loadProfile(AuthUser authUser) async {
    try {
      var profile = await _userRepository.loadProfile(authUser.uid);
      if (profile != null) return profile;

      final now = DateTime.now();
      profile = UserProfile(
        uid: authUser.uid,
        email: authUser.email,
        displayName: authUser.displayName,
        roles: {UserRole.student},
        permissionOverrides: const {},
        status: 'active',
        createdAt: now,
        updatedAt: now,
      );
      await _userRepository.createProfile(profile);
      return profile;
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      debugPrint('Firestore profile denied; using student profile.');
      return _studentProfile(authUser);
    }
  }

  Future<AccessGrant> _loadAccessGrant(String uid) async {
    try {
      return await _accessGrantRepository.loadAccessGrant(uid) ??
          const AccessGrant.empty();
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      debugPrint('Firestore access denied; using empty access grant.');
      return const AccessGrant.empty();
    }
  }

  Future<CourseHistory> _loadCourseHistory(String uid) async {
    try {
      return await _courseHistoryRepository.loadHistory(uid) ??
          const CourseHistory.empty();
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      debugPrint('Firestore history denied; using empty history.');
      return const CourseHistory.empty();
    }
  }

  UserProfile _studentProfile(AuthUser authUser) {
    final now = DateTime.now();
    return UserProfile(
      uid: authUser.uid,
      email: authUser.email,
      displayName: authUser.displayName,
      roles: {UserRole.student},
      permissionOverrides: const {},
      status: 'active',
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    _lastAttemptEmail = email;
    _status = AuthStatus.loading;
    _error = null;
    _isSigningIn = true;
    notifyListeners();
    try {
      final authUser = await _authService.signIn(
        email: email,
        password: password,
      );
      await _handleAuthUser(authUser);
    } on AuthException catch (error) {
      _setError(error.message);
    } catch (error) {
      _setError(error.toString());
    }
    _isSigningIn = false;
    notifyListeners();
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _lastAttemptEmail = email;
    _status = AuthStatus.loading;
    _error = null;
    _isSigningIn = true;
    notifyListeners();
    try {
      final authUser = await _authService.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      await _handleAuthUser(authUser);
    } on AuthException catch (error) {
      _setError(error.message);
    } catch (error) {
      _setError(error.toString());
    }
    _isSigningIn = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } on AuthException catch (error) {
      _setError(error.message);
    } catch (error) {
      _setError(error.toString());
    }
  }

  Future<void> markUnitStarted({
    required String courseId,
    required String unitId,
  }) async {
    if (!isAuthenticated || _authUser == null) {
      throw const AuthException(
        'Debes iniciar sesión para guardar el historial.',
      );
    }
    final history = _courseHistory.markUnitStarted(
      courseId: courseId,
      unitId: unitId,
      now: DateTime.now(),
    );
    await _courseHistoryRepository.saveHistory(_authUser!.uid, history);
    _courseHistory = history;
    notifyListeners();
  }

  Future<void> markUnitCompleted({
    required String courseId,
    required String unitId,
  }) async {
    if (!isAuthenticated || _authUser == null) {
      throw const AuthException(
        'Debes iniciar sesión para guardar el historial.',
      );
    }
    final history = _courseHistory.markUnitCompleted(
      courseId: courseId,
      unitId: unitId,
      now: DateTime.now(),
    );
    await _courseHistoryRepository.saveHistory(_authUser!.uid, history);
    _courseHistory = history;
    notifyListeners();
  }

  bool can(Permission permission) => _profile?.can(permission) ?? false;

  bool canAccessSection({
    required String courseId,
    required String sectionId,
    required bool isFreemium,
    DateTime? now,
  }) {
    if (can(Permission.contentReadAll)) return true;
    return _accessGrant.canAccessSection(
      courseId,
      sectionId,
      isFreemium,
      now ?? DateTime.now(),
    );
  }

  Future<List<UserProfile>> loadProfiles() async {
    if (!can(Permission.usersManage)) {
      throw const AuthException('No tienes permiso para gestionar usuarios.');
    }
    return _userRepository.loadProfiles();
  }

  Future<void> updateProfile(UserProfile profile) async {
    if (!can(Permission.usersManage)) {
      throw const AuthException('No tienes permiso para gestionar usuarios.');
    }
    await _userRepository.updateProfile(profile);
    if (_profile?.uid == profile.uid) {
      _profile = profile;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
