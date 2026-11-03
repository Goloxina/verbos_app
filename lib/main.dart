import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/verbos_app.dart';
import 'core/services/storage_service.dart';
import 'core/state/app_state.dart';
import 'features/courses/services/progress_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializar almacenamiento persistente
  await StorageService().init();
  // Cargar progreso guardado
  await ProgressService().loadProgress();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const VerbosApp(),
    ),
  );
}
