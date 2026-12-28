import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/verbos_app.dart';
import 'core/auth/services/firebase_auth_service.dart';
import 'core/auth/services/firestore_course_history_repository.dart';
import 'core/auth/services/firestore_user_repository.dart';
import 'core/auth/state/auth_state.dart';
import 'core/services/storage_service.dart';
import 'core/state/app_state.dart';
import 'features/courses/services/progress_service.dart';
import 'features/courses/services/course_service.dart';
import 'features/admin/state/admin_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inicializar almacenamiento persistente
  await StorageService().init();
  // Cargar progreso guardado
  await ProgressService().loadProgress();
  // Inicializar admin state
  final adminState = AdminState();
  await adminState.initialize();
  // Inicializar autenticación y perfil de usuario
  final authState = AuthState(
    authService: FirebaseAuthService(),
    userRepository: FirestoreUserRepository(),
    accessGrantRepository: FirestoreAccessGrantRepository(),
    courseHistoryRepository: FirestoreCourseHistoryRepository(),
  );
  await authState.initialize();
  // Inicializar course service (usa Firebase)
  final courseService = CourseService();
  await courseService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider.value(value: authState),
        ChangeNotifierProvider.value(value: adminState),
        ChangeNotifierProvider.value(value: courseService),
      ],
      child: const VerbosApp(),
    ),
  );
}
