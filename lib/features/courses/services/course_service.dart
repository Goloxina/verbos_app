import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../models/course_status.dart';
import '../models/unit.dart';
import '../models/unit_status.dart';
import '../models/content_block.dart';
import '../models/exercise.dart';
import '../models/exercise_group.dart';
import 'course_firebase_service.dart';

/// Servicio principal del módulo de cursos.
///
/// Orquesta las operaciones de negocio: CRUD, búsqueda, ordenación.
/// Usa [CourseFirebaseService] para persistencia en Firebase Firestore.
class CourseService extends ChangeNotifier {
  final CourseFirebaseService _firebase = CourseFirebaseService();

  // Estado interno (no expuesto directamente)
  List<Course> _courses = [];
  List<Unit> _units = [];

  // ===== INICIALIZACIÓN =====

  /// Carga todos los datos desde Firebase Firestore.
  Future<void> initialize() async {
    _courses = await _firebase.loadCourses();
    _units = await _firebase.loadUnits();
    notifyListeners();
  }

  // ===== GETTERS =====

  List<Course> get courses => List.unmodifiable(_courses);
  List<Unit> get units => List.unmodifiable(_units);

  int get courseCount => _courses.length;
  int get unitCount => _units.length;

  /// Obtiene un curso por ID.
  Course? getCourse(String id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Obtiene una unidad por ID.
  Unit? getUnit(String id) {
    try {
      return _units.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  Exercise? getExercise(String unitId, String exerciseId) {
    final unit = getUnit(unitId);
    if (unit == null) return null;
    for (final exercise in unit.exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }

  /// Obtiene todas las unidades de un curso.
  List<Unit> getUnitsByCourse(String courseId) {
    return _units.where((u) => u.courseId == courseId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  /// Obtiene todas las unidades publicadas de un curso.
  List<Unit> getPublishedUnitsByCourse(String courseId) {
    return getUnitsByCourse(
      courseId,
    ).where((u) => u.status == UnitStatus.published).toList();
  }

  /// Obtiene todos los cursos publicados.
  List<Course> getPublishedCourses() {
    return _courses.where((c) => c.status == CourseStatus.published).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  // ===== CRUD: CURSOS =====

  /// Crea un nuevo curso.
  Future<Course> createCourse(Course course) async {
    _courses.add(course);
    await _persistCourses();
    notifyListeners();
    return course;
  }

  /// Actualiza un curso existente.
  Future<void> updateCourse(Course course) async {
    final index = _courses.indexWhere((c) => c.id == course.id);
    if (index == -1) {
      throw Exception('Curso no encontrado: ${course.id}');
    }
    _courses[index] = course;
    await _persistCourses();
    notifyListeners();
  }

  /// Elimina un curso por ID.
  Future<void> deleteCourse(String id) async {
    await _firebase.deleteCourse(id);
    _courses.removeWhere((c) => c.id == id);
    // También eliminar unidades del curso
    _units.removeWhere((u) => u.courseId == id);
    notifyListeners();
  }

  // ===== CRUD: UNIDADES =====

  /// Crea una nueva unidad.
  Future<Unit> createUnit(Unit unit) async {
    _units.add(unit);
    // Añadir el ID de la unidad al curso
    final courseIndex = _courses.indexWhere((c) => c.id == unit.courseId);
    if (courseIndex != -1) {
      _courses[courseIndex].unitIds.add(unit.id);
      await _persistCourses();
    }
    await _persistUnits();
    notifyListeners();
    return unit;
  }

  /// Actualiza una unidad existente.
  Future<void> updateUnit(Unit unit) async {
    final index = _units.indexWhere((u) => u.id == unit.id);
    if (index == -1) {
      throw Exception('Unidad no encontrada: ${unit.id}');
    }
    _units[index] = unit;
    await _persistUnits();
    notifyListeners();
  }

  /// Elimina una unidad por ID.
  Future<void> deleteUnit(String id) async {
    await _firebase.deleteUnit(id);
    _units.removeWhere((u) => u.id == id);
    // Eliminar referencia del curso
    for (final course in _courses) {
      course.unitIds.remove(id);
    }
    await _persistUnits();
    await _persistCourses();
    notifyListeners();
  }

  /// Actualiza un bloque de contenido existente.
  Future<void> updateContentBlock(
    String unitId,
    String blockId,
    ContentBlock block, {
    required bool isInductive,
  }) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) {
      throw Exception('Unidad no encontrada: $unitId');
    }

    final unit = _units[unitIndex];
    final blocks = isInductive ? unit.inductiveBlocks : unit.theoryBlocks;
    final blockIndex = blocks.indexWhere((b) => b.id == blockId);
    if (blockIndex == -1) {
      throw Exception('Bloque no encontrado: $blockId');
    }

    blocks[blockIndex] = block;
    await _persistUnits();
    notifyListeners();
  }

  // ===== BLOQUES DE CONTENIDO =====

  /// Añade un bloque de contenido a una unidad.
  Future<void> addContentBlock(
    String unitId,
    ContentBlock block, {
    required bool isInductive,
  }) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) {
      throw Exception('Unidad no encontrada: $unitId');
    }

    final unit = _units[unitIndex];
    if (isInductive) {
      unit.inductiveBlocks.add(block);
    } else {
      unit.theoryBlocks.add(block);
    }

    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  /// Elimina un bloque de contenido de una unidad.
  Future<void> removeContentBlock(
    String unitId,
    String blockId, {
    required bool isInductive,
  }) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    if (isInductive) {
      unit.inductiveBlocks.removeWhere((b) => b.id == blockId);
    } else {
      unit.theoryBlocks.removeWhere((b) => b.id == blockId);
    }

    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  /// Reordena bloques de contenido de una unidad.
  Future<void> reorderContentBlocks(
    String unitId,
    List<String> blockIds, {
    required bool isInductive,
  }) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    List<ContentBlock> blocks = isInductive
        ? unit.inductiveBlocks
        : unit.theoryBlocks;

    // Reordenar según la lista de IDs
    final ordered = <ContentBlock>[];
    for (final id in blockIds) {
      final block = blocks.firstWhere(
        (b) => b.id == id,
        orElse: () => blocks.first,
      );
      ordered.add(block);
    }

    if (isInductive) {
      unit.inductiveBlocks = ordered;
    } else {
      unit.theoryBlocks = ordered;
    }

    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  // ===== EJERCICIOS =====

  /// Crea un grupo de ejercicios para una unidad.
  Future<ExerciseGroup> createExerciseGroup(
    String unitId,
    ExerciseGroup group,
  ) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) {
      throw Exception('Unidad no encontrada: $unitId');
    }

    final unit = _units[unitIndex];
    unit.exerciseGroups.add(group);

    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
    return group;
  }

  /// Añade un ejercicio a un grupo.
  Future<void> addExerciseToGroup(
    String unitId,
    String groupId,
    Exercise exercise,
  ) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    final groupIndex = unit.exerciseGroups.indexWhere((g) => g.id == groupId);
    if (groupIndex == -1) return;

    final existingIndex = unit.exercises.indexWhere((e) => e.id == exercise.id);
    if (existingIndex == -1) {
      unit.exercises.add(exercise);
    } else {
      unit.exercises[existingIndex] = exercise;
    }

    final group = unit.exerciseGroups[groupIndex];
    group.addExercise(exercise.id);

    unit.exerciseGroups[groupIndex] = group;
    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  Future<void> updateExercise(
    String unitId,
    String exerciseId,
    Exercise exercise,
  ) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) {
      throw Exception('Unidad no encontrada: $unitId');
    }

    final unit = _units[unitIndex];
    final exerciseIndex = unit.exercises.indexWhere((e) => e.id == exerciseId);
    if (exerciseIndex == -1) {
      throw Exception('Ejercicio no encontrado: $exerciseId');
    }

    unit.exercises[exerciseIndex] = exercise;
    await _persistUnits();
    notifyListeners();
  }

  /// Elimina un ejercicio de un grupo.
  Future<void> removeExerciseFromGroup(
    String unitId,
    String groupId,
    String exerciseId,
  ) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    final groupIndex = unit.exerciseGroups.indexWhere((g) => g.id == groupId);
    if (groupIndex == -1) return;

    final group = unit.exerciseGroups[groupIndex];
    group.removeExercise(exerciseId);
    unit.exercises.removeWhere((e) => e.id == exerciseId);

    unit.exerciseGroups[groupIndex] = group;
    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  /// Elimina un grupo de ejercicios de una unidad.
  Future<void> deleteExerciseGroup(String unitId, String groupId) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    final groupIndex = unit.exerciseGroups.indexWhere((g) => g.id == groupId);
    if (groupIndex == -1) return;

    final exerciseIds = List<String>.from(
      unit.exerciseGroups[groupIndex].exerciseIds,
    );
    unit.exerciseGroups.removeAt(groupIndex);
    unit.exercises.removeWhere((e) => exerciseIds.contains(e.id));

    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  // ===== RELACIONES =====

  /// Añade vocabulario a una unidad.
  Future<void> addVocabularyToUnit(String unitId, String vocabularyId) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    if (!unit.vocabularyIds.contains(vocabularyId)) {
      unit.vocabularyIds.add(vocabularyId);
      _units[unitIndex] = unit;
      await _persistUnits();
      notifyListeners();
    }
  }

  /// Elimina vocabulario de una unidad.
  Future<void> removeVocabularyFromUnit(
    String unitId,
    String vocabularyId,
  ) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    unit.vocabularyIds.remove(vocabularyId);
    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  // ===== PERSISTENCIA INTERNA =====

  Future<void> _persistCourses() async {
    await _firebase.saveCourses(_courses);
  }

  Future<void> _persistUnits() async {
    await _firebase.saveUnits(_units);
  }
}
