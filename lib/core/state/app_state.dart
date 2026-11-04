import '../models/tense.dart';
import '../models/verb.dart';
import '../models/direction.dart';
import '../data/demo_verbs.dart';
import 'package:flutter/material.dart';

enum AppTheme { neutral, mint, berry, sun, ocean }

enum LearningMode { free, guided }

enum PretNaming { perfectoSimple, indefinido }

enum ExamType { dele, siele }

enum CefrLevel { a1, a2, b1, b2, c1, c2 }

class ExamModel {
  final String id;
  final String title;
  final ExamType examType;
  final CefrLevel level;
  final String description;
  final int unlockCost; // ejercicios completados para desbloquear (0 = ya disponible)
  bool isUnlocked;

  ExamModel({
    required this.id,
    required this.title,
    required this.examType,
    required this.level,
    required this.description,
    required this.unlockCost,
    this.isUnlocked = false,
  });
}

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int unlockCost; // ejercicios completados para desbloquear

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlockCost,
  });
}

class UnlockableContent {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int unlockCost; // ejercicios completados para desbloquear

  const UnlockableContent({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlockCost,
  });
}

const Map<AppTheme, int> kThemeSeeds = {
  AppTheme.neutral: 0xFF7A6F63,
  AppTheme.mint: 0xFF2E7D32,
  AppTheme.berry: 0xFF8E24AA,
  AppTheme.sun: 0xFFF9A825,
  AppTheme.ocean: 0xFF0288D1,
};

final List<Verb> allVerbs = demoVerbs;

class AppState extends ChangeNotifier {
  // Ajustes
  Direction studyDirection = Direction.esToEn;
  final Set<Tense> selectedTenses = {Tense.presente};
  bool irregularOnly = false;

  // Contenido sensible
  int userAge = 0; // 0 si no configurado
  bool allow16 = false; // se desbloqueará por progreso + PIN
  bool allow18 = false;

  // Progreso simple (placeholder)
  int practicedVerbCount = 0;
  int practiceDays = 0;

  // Lista de "conocidos"
  final Set<String> knownVerbs = {};

  // ===== Modos de aprendizaje =====
  LearningMode learningMode = LearningMode.free; // por defecto: libre

  void setLearningMode(LearningMode mode) {
    learningMode = mode;
    notifyListeners();
  }

  // ===== Nomenclatura de pretérito =====
  PretNaming pretNaming = PretNaming.perfectoSimple; // por defecto: perfecto simple

  void setPretNaming(PretNaming naming) {
    pretNaming = naming;
    notifyListeners();
  }

  // String legible del nombre del pretérito
  String get pretName {
    switch (pretNaming) {
      case PretNaming.perfectoSimple:
        return 'pretérito perfecto simple';
      case PretNaming.indefinido:
        return 'pretérito indefinido';
    }
  }

  // ===== LOGROS =====
  final List<AchievementModel> achievements = [
    AchievementModel(
      id: 'ach-first-exercise',
      title: 'Primer ejercicio',
      description: 'Completa tu primer ejercicio',
      icon: Icons.rocket_launch,
      unlockCost: 1,
    ),
    AchievementModel(
      id: 'ach-seven-days',
      title: 'Racha de 7 días',
      description: 'Practica 7 días seguidos',
      icon: Icons.local_fire_department,
      unlockCost: 7,
    ),
    AchievementModel(
      id: 'ach-100-exercises',
      title: '100 ejercicios',
      description: 'Completa 100 ejercicios',
      icon: Icons.emoji_events,
      unlockCost: 100,
    ),
    AchievementModel(
      id: 'ach-dele-passed',
      title: 'Examen aprobado',
      description: 'Aprueba un examen DELE/SIELE',
      icon: Icons.workspace_premium,
      unlockCost: 0,
    ),
    AchievementModel(
      id: 'ach-500-exercises',
      title: 'Medio millar',
      description: 'Completa 500 ejercicios',
      icon: Icons.celebration_outlined,
      unlockCost: 500,
    ),
  ];

  final Set<String> unlockedAchievements = {};

  bool isAchievementUnlocked(String id) => unlockedAchievements.contains(id);

  void checkAchievements() {
    for (final achievement in achievements) {
      if (!unlockedAchievements.contains(achievement.id)) {
        if (practicedVerbCount >= achievement.unlockCost) {
          unlockedAchievements.add(achievement.id);
          notifyListeners();
        }
      }
    }
  }

  // ===== VIDEOS DESBLOQUEABLES =====
  final List<UnlockableContent> unlockableVideos = [
    UnlockableContent(
      id: 'vid-spain-tour',
      title: 'Tour virtual por España',
      description: 'Recorre ciudades españolas y aprende vocabulario',
      icon: Icons.videocam,
      color: const Color(0xFFE57373),
      unlockCost: 20,
    ),
    UnlockableContent(
      id: 'vid-cooking',
      title: 'Cocina española',
      description: 'Aprende vocabulario de cocina con recetas reales',
      icon: Icons.videocam,
      color: const Color(0xFFE57373),
      unlockCost: 30,
    ),
    UnlockableContent(
      id: 'vid-music',
      title: 'Música en español',
      description: 'Canciones populares para practicar comprensión auditiva',
      icon: Icons.videocam,
      color: const Color(0xFFE57373),
      unlockCost: 40,
    ),
    UnlockableContent(
      id: 'vid-story',
      title: 'Cuentos cortos',
      description: 'Historias narradas para mejorar comprensión',
      icon: Icons.videocam,
      color: const Color(0xFFE57373),
      unlockCost: 50,
    ),
  ];

  final Set<String> unlockedVideos = {};

  bool isVideoUnlocked(String id) => unlockedVideos.contains(id);

  bool canUnlockVideo(UnlockableContent video) =>
      !unlockedVideos.contains(video.id) && practicedVerbCount >= video.unlockCost;

  void unlockVideo(String id) {
    if (!unlockedVideos.contains(id)) {
      unlockedVideos.add(id);
      notifyListeners();
    }
  }

  // ===== RECETAS DESBLOQUEABLES =====
  final List<UnlockableContent> unlockableRecipes = [
    UnlockableContent(
      id: 'rec-tortilla',
      title: 'Tortilla española',
      description: 'Ingredientes, pasos y vocabulario de cocina',
      icon: Icons.restaurant,
      color: const Color(0xFFFFA726),
      unlockCost: 15,
    ),
    UnlockableContent(
      id: 'rec-paella',
      title: 'Paella valenciana',
      description: 'La receta clásica con vocabulario regional',
      icon: Icons.restaurant,
      color: const Color(0xFFFFA726),
      unlockCost: 25,
    ),
    UnlockableContent(
      id: 'rec-gazpacho',
      title: 'Gazpacho andaluz',
      description: 'Receta fría con vocabulario de verduras',
      icon: Icons.restaurant,
      color: const Color(0xFFFFA726),
      unlockCost: 35,
    ),
    UnlockableContent(
      id: 'rec-churros',
      title: 'Churros con chocolate',
      description: 'Desayuno español con vocabulario de dulces',
      icon: Icons.restaurant,
      color: const Color(0xFFFFA726),
      unlockCost: 45,
    ),
  ];

  final Set<String> unlockedRecipes = {};

  bool isRecipeUnlocked(String id) => unlockedRecipes.contains(id);

  bool canUnlockRecipe(UnlockableContent recipe) =>
      !unlockedRecipes.contains(recipe.id) && practicedVerbCount >= recipe.unlockCost;

  void unlockRecipe(String id) {
    if (!unlockedRecipes.contains(id)) {
      unlockedRecipes.add(id);
      notifyListeners();
    }
  }

  // ===== POESÍAS DESBLOQUEABLES =====
  final List<UnlockableContent> unlockablePoems = [
    UnlockableContent(
      id: 'poem-love',
      title: 'Poema de amor (García Lorca)',
      description: 'Poema clásico con vocabulario literario',
      icon: Icons.format_quote,
      color: const Color(0xFF81C784),
      unlockCost: 20,
    ),
    UnlockableContent(
      id: 'poem-nature',
      title: 'Poema de la naturaleza (Machado)',
      description: 'Versos sobre el paisaje español',
      icon: Icons.format_quote,
      color: const Color(0xFF81C784),
      unlockCost: 30,
    ),
    UnlockableContent(
      id: 'poem-time',
      title: 'Poema del tiempo (Neruda)',
      description: 'Poesía en español con vocabulario abstracto',
      icon: Icons.format_quote,
      color: const Color(0xFF81C784),
      unlockCost: 40,
    ),
    UnlockableContent(
      id: 'poem-city',
      title: 'Poema de la ciudad (Vallejo)',
      description: 'Versos urbanos con vocabulario cotidiano',
      icon: Icons.format_quote,
      color: const Color(0xFF81C784),
      unlockCost: 50,
    ),
  ];

  final Set<String> unlockedPoems = {};

  bool isPoemUnlocked(String id) => unlockedPoems.contains(id);

  bool canUnlockPoem(UnlockableContent poem) =>
      !unlockedPoems.contains(poem.id) && practicedVerbCount >= poem.unlockCost;

  void unlockPoem(String id) {
    if (!unlockedPoems.contains(id)) {
      unlockedPoems.add(id);
      notifyListeners();
    }
  }

  // ===== Progreso de exámenes =====
  final Map<String, int> examScores = {}; // id -> última puntuación

  void setExamScore(String examId, int score) {
    examScores[examId] = score;
    notifyListeners();
  }

  int? getExamScore(String examId) => examScores[examId];

  // ===== Desbloqueables de exámenes =====
  final List<ExamModel> examModels = [
    ExamModel(
      id: 'dele-a1-reading',
      title: 'DELE A1 — Comprensión lectora',
      examType: ExamType.dele,
      level: CefrLevel.a1,
      description: 'Simulacro de lectura del examen DELE nivel A1.',
      unlockCost: 0,
      isUnlocked: true,
    ),
    ExamModel(
      id: 'dele-a1-listening',
      title: 'DELE A1 — Comprensión auditiva',
      examType: ExamType.dele,
      level: CefrLevel.a1,
      description: 'Simulacro de audio del examen DELE nivel A1.',
      unlockCost: 0,
      isUnlocked: true,
    ),
    ExamModel(
      id: 'dele-a2-reading',
      title: 'DELE A2 — Comprensión lectora',
      examType: ExamType.dele,
      level: CefrLevel.a2,
      description: 'Simulacro de lectura del examen DELE nivel A2.',
      unlockCost: 10,
    ),
    ExamModel(
      id: 'dele-a2-listening',
      title: 'DELE A2 — Comprensión auditiva',
      examType: ExamType.dele,
      level: CefrLevel.a2,
      description: 'Simulacro de audio del examen DELE nivel A2.',
      unlockCost: 15,
    ),
    ExamModel(
      id: 'dele-b1-full',
      title: 'DELE B1 — Examen completo',
      examType: ExamType.dele,
      level: CefrLevel.b1,
      description: 'Simulacro completo del examen DELE nivel B1.',
      unlockCost: 30,
    ),
    ExamModel(
      id: 'dele-b2-full',
      title: 'DELE B2 — Examen completo',
      examType: ExamType.dele,
      level: CefrLevel.b2,
      description: 'Simulacro completo del examen DELE nivel B2.',
      unlockCost: 50,
    ),
    ExamModel(
      id: 'siele-a1',
      title: 'SIELE — Módulo A1',
      examType: ExamType.siele,
      level: CefrLevel.a1,
      description: 'Simulacro SIELE nivel A1.',
      unlockCost: 0,
      isUnlocked: true,
    ),
    ExamModel(
      id: 'siele-a2',
      title: 'SIELE — Módulo A2',
      examType: ExamType.siele,
      level: CefrLevel.a2,
      description: 'Simulacro SIELE nivel A2.',
      unlockCost: 10,
    ),
    ExamModel(
      id: 'siele-b1',
      title: 'SIELE — Módulo B1',
      examType: ExamType.siele,
      level: CefrLevel.b1,
      description: 'Simulacro SIELE nivel B1.',
      unlockCost: 30,
    ),
    ExamModel(
      id: 'siele-b2',
      title: 'SIELE — Módulo B2',
      examType: ExamType.siele,
      level: CefrLevel.b2,
      description: 'Simulacro SIELE nivel B2.',
      unlockCost: 50,
    ),
  ];

  void unlockExamModel(String examId) {
    final model = examModels.firstWhere(
      (m) => m.id == examId,
      orElse: () => throw Exception('Exam model not found: $examId'),
    );
    if (!model.isUnlocked && practicedVerbCount >= model.unlockCost) {
      model.isUnlocked = true;
      notifyListeners();
    }
  }

  bool canUnlockExam(ExamModel model) =>
      !model.isUnlocked && practicedVerbCount >= model.unlockCost;

  int get unlockCostForNextExam => examModels
      .where((m) => !m.isUnlocked)
      .map((m) => m.unlockCost)
      .fold<int>(999, (min, cost) => cost < min ? cost : min);

  // Datos de demo
  final List<Verb> allVerbs = demoVerbs;

  // Toggles
  void toggleKnown(String inf) {
    if (knownVerbs.contains(inf)) {
      knownVerbs.remove(inf);
    } else {
      knownVerbs.add(inf);
    }
    notifyListeners();
  }

  void toggleTense(Tense t) {
    if (selectedTenses.contains(t)) {
      selectedTenses.remove(t);
    } else {
      selectedTenses.add(t);
    }
    if (selectedTenses.isEmpty) selectedTenses.add(Tense.presente);
    notifyListeners();
  }

  void setIrregularOnly(bool v) {
    irregularOnly = v;
    notifyListeners();
  }

  void setDirection(Direction d) {
    studyDirection = d;
    notifyListeners();
  }

  List<Verb> filteredVerbs({bool onlyKnown = false}) {
    final list = allVerbs.where((v) {
      if (irregularOnly && !v.irregular) return false;
      if (onlyKnown && !knownVerbs.contains(v.infinitive)) return false;
      return true;
    }).toList()..sort((a, b) => a.infinitive.compareTo(b.infinitive));
    return list;
  }

  // Siempre debe haber al menos 1 tiempo activo
  void ensureSomeTense() {
    if (selectedTenses.isEmpty) {
      selectedTenses.add(Tense.presente);
    }
  }

  // ======= TEMA / CONFIGURACIÓN =======
  AppTheme appTheme = AppTheme.neutral; // paleta
  ThemeMode themeMode = ThemeMode.system; // claro/oscuro automático por sistema

  void setAppTheme(AppTheme t) {
    appTheme = t;
    notifyListeners();
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    notifyListeners();
  }

  // Botón “Restablecer tiempos” -> elegimos un set seguro
  void resetTensesToDefault() {
    selectedTenses
      ..clear()
      ..addAll({Tense.presente});
    notifyListeners();
  }
}
