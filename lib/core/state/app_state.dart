import 'package:flutter/foundation.dart';
import '../models/tense.dart';
import '../models/verb.dart';
import '../models/direction.dart';
import '../data/demo_verbs.dart';
import 'package:flutter/material.dart';

enum AppTheme { neutral, mint, berry, sun, ocean }

const Map<AppTheme, int> kThemeSeeds = {
  AppTheme.neutral: 0xFF7A6F63,
  AppTheme.mint:    0xFF2E7D32,
  AppTheme.berry:   0xFF8E24AA,
  AppTheme.sun:     0xFFF9A825,
  AppTheme.ocean:   0xFF0288D1,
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
    }).toList()
      ..sort((a, b) => a.infinitive.compareTo(b.infinitive));
    return list;
  }
  // Siempre debe haber al menos 1 tiempo activo
  void ensureSomeTense() {
    if (selectedTenses.isEmpty) {
      selectedTenses.add(Tense.presente);
    }
  }

  // ======= TEMA / CONFIGURACIÓN =======
  AppTheme appTheme = AppTheme.neutral;  // paleta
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
      ..addAll({ Tense.presente });
    notifyListeners();
  }

}
