import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/verbos_app.dart';
import 'core/services/storage_service.dart';
import 'core/state/app_state.dart';
import 'features/courses/services/progress_service.dart';
import 'features/admin/state/admin_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializar almacenamiento persistente
  await StorageService().init();
  // Cargar progreso guardado
  await ProgressService().loadProgress();
  // Inicializar admin state
  final adminState = AdminState();
  await adminState.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider.value(value: adminState),
      ],
      child: const VerbosApp(),
    ),
  );
}
