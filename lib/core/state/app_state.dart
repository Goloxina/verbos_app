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

  // ===== Niveles CEFR desbloqueados =====
  final Set<CefrLevel> unlockedLevels = {CefrLevel.a1};

  void unlockLevel(CefrLevel level) {
    if (unlockedLevels.contains(level)) return;
    unlockedLevels.add(level);
    notifyListeners();
  }

  bool isLevelUnlocked(CefrLevel level) => unlockedLevels.contains(level);

  // Obtener siguiente nivel para desbloquear
  CefrLevel? get nextLevelToUnlock {
    const all = CefrLevel.values;
    for (int i = 1; i < all.length; i++) {
      if (!unlockedLevels.contains(all[i])) return all[i];
    }
    return null; // todos desbloqueados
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
