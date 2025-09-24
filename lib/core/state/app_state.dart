import 'package:flutter/foundation.dart';
import '../models/tense.dart';
import '../models/verb.dart';
import '../models/direction.dart';
import '../data/demo_verbs.dart';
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

// Botón “Restablecer tiempos” -> elegimos un set seguro
  void resetTensesToDefault() {
    selectedTenses
      ..clear()
      ..addAll({ Tense.presente });
    notifyListeners();
  }

}
