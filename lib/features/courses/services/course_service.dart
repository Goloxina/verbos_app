import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/state/app_state.dart';
import '../models/course.dart';
import '../models/course_status.dart';
import '../models/unit.dart';
import '../models/unit_status.dart';
import '../models/content_block.dart';
import '../models/exercise.dart';
import '../models/exercise_group.dart';
import '../models/media_asset.dart';
import 'course_storage.dart';

/// Servicio principal del módulo de cursos.
///
/// Orquesta las operaciones de negocio: CRUD, búsqueda, ordenación.
/// No accede directamente a SharedPreferences — delega en [CourseStorage].
class CourseService extends ChangeNotifier {
  final CourseStorage _storage = CourseStorage();

  // Estado interno (no expuesto directamente)
  List<Course> _courses = [];
  List<Unit> _units = [];

  // ===== INICIALIZACIÓN =====

  /// Carga todos los datos desde almacenamiento.
  Future<void> initialize() async {
    _courses = await _storage.loadCourses();
    _units = await _storage.loadUnits();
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

  /// Obtiene todas las unidades de un curso.
  List<Unit> getUnitsByCourse(String courseId) {
    return _units
        .where((u) => u.courseId == courseId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  /// Obtiene todas las unidades publicadas de un curso.
  List<Unit> getPublishedUnitsByCourse(String courseId) {
    return getUnitsByCourse(courseId)
        .where((u) => u.status == UnitStatus.published)
        .toList();
  }

  /// Obtiene todos los cursos publicados.
  List<Course> getPublishedCourses() {
    return _courses
        .where((c) => c.status == CourseStatus.published)
        .toList()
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
    _courses.removeWhere((c) => c.id == id);
    // También eliminar unidades del curso
    _units.removeWhere((u) => u.courseId == id);
    await _persistCourses();
    await _persistUnits();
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
    _units.removeWhere((u) => u.id == id);
    // Eliminar referencia del curso
    for (final course in _courses) {
      course.unitIds.remove(id);
    }
    await _persistUnits();
    await _persistCourses();
    notifyListeners();
  }

  // ===== BLOQUES DE CONTENIDO =====

  /// Añade un bloque de contenido a una unidad.
  Future<void> addContentBlock(String unitId, ContentBlock block,
      {required bool isInductive}) async {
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
  Future<void> removeContentBlock(String unitId, String blockId,
      {required bool isInductive}) async {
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
  Future<void> reorderContentBlocks(String unitId, List<String> blockIds,
      {required bool isInductive}) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    List<ContentBlock> blocks = isInductive
        ? unit.inductiveBlocks
        : unit.theoryBlocks;

    // Reordenar según la lista de IDs
    final ordered = <ContentBlock>[];
    for (final id in blockIds) {
      final block = blocks.firstWhere((b) => b.id == id, orElse: () => blocks.first);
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
  Future<ExerciseGroup> createExerciseGroup(String unitId, ExerciseGroup group) async {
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
  Future<void> addExerciseToGroup(String unitId, String groupId, Exercise exercise) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    final groupIndex = unit.exerciseGroups.indexWhere((g) => g.id == groupId);
    if (groupIndex == -1) return;

    final group = unit.exerciseGroups[groupIndex];
    group.addExercise(exercise.id);

    unit.exerciseGroups[groupIndex] = group;
    _units[unitIndex] = unit;
    await _persistUnits();
    notifyListeners();
  }

  /// Elimina un ejercicio de un grupo.
  Future<void> removeExerciseFromGroup(String unitId, String groupId, String exerciseId) async {
    final unitIndex = _units.indexWhere((u) => u.id == unitId);
    if (unitIndex == -1) return;

    final unit = _units[unitIndex];
    final groupIndex = unit.exerciseGroups.indexWhere((g) => g.id == groupId);
    if (groupIndex == -1) return;

    final group = unit.exerciseGroups[groupIndex];
    group.removeExercise(exerciseId);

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
    unit.exerciseGroups.removeWhere((g) => g.id == groupId);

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
  Future<void> removeVocabularyFromUnit(String unitId, String vocabularyId) async {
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
    await _storage.saveCourses(_courses);
  }

  Future<void> _persistUnits() async {
    await _storage.saveUnits(_units);
  }
}
