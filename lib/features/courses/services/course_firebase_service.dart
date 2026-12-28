import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:verbos_app/core/state/app_state.dart';

import '../models/course.dart';
import '../models/course_status.dart';
import '../models/unit.dart';
import '../models/unit_status.dart';
import '../models/content_block.dart';
import '../models/exercise_group.dart';
import '../models/exercise.dart';
import '../models/content_type.dart';
import '../models/exercise_type.dart';

/// Servicio de Firebase para cursos y unidades.
///
/// Reemplaza [CourseStorage] usando Firestore en lugar de localStorage.
class CourseFirebaseService {
  static const String _coursesCollection = 'courses';
  static const String _unitsCollection = 'units';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== CURSOS =====

  Future<List<Course>> loadCourses() async {
    try {
      final snapshot = await _firestore.collection(_coursesCollection).get();

      final courses = snapshot.docs.map((doc) {
        final data = doc.data();
        return Course(
          id: doc.id,
          name: data['name'] as String? ?? '',
          description: data['description'] as String?,
          coverImage: data['coverImage'] as String?,
          level: _parseCefrLevel(data['level'] as String?),
          order: data['order'] as int? ?? 0,
          status: _parseCourseStatus(data['status'] as String?),
          unitIds: _toListOfString(data['unitIds']),
          createdAt: _parseDateTime(data['createdAt']),
          updatedAt: _parseDateTime(data['updatedAt']),
        );
      }).toList();

      courses.sort((a, b) => a.order.compareTo(b.order));
      return courses;
    } catch (e) {
      debugPrint('Error loading courses from Firebase: $e');
      return [];
    }
  }

  Future<void> saveCourses(List<Course> courses) async {
    try {
      final batch = _firestore.batch();
      for (final course in courses) {
        final docRef = _firestore.collection(_coursesCollection).doc(course.id);
        batch.set(docRef, course.toJson(), SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error saving courses to Firebase: $e');
      rethrow;
    }
  }

  Future<void> deleteCourse(String id) async {
    try {
      await _firestore.collection(_coursesCollection).doc(id).delete();
      // También eliminar unidades del curso
      final unitsSnapshot = await _firestore
          .collection(_unitsCollection)
          .where('courseId', isEqualTo: id)
          .get();
      final batch = _firestore.batch();
      for (final unitDoc in unitsSnapshot.docs) {
        batch.delete(unitDoc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error deleting course from Firebase: $e');
      rethrow;
    }
  }

  // ===== UNIDADES =====

  Future<List<Unit>> loadUnits() async {
    try {
      final snapshot = await _firestore.collection(_unitsCollection).get();

      final units = snapshot.docs.map((doc) {
        final data = doc.data();
        return Unit(
          id: doc.id,
          name: data['name'] as String? ?? '',
          nameTranslations: _parseNameTranslations(data['nameTranslations']),
          description: data['description'] as String?,
          courseId: data['courseId'] as String? ?? '',
          level: _parseCefrLevel(data['level'] as String?),
          order: data['order'] as int? ?? 0,
          status: _parseUnitStatus(data['status'] as String?),
          isFreemium: data['isFreemium'] as bool? ?? false,
          inductiveBlocks: _parseContentBlocks(data['inductiveBlocks']),
          theoryBlocks: _parseContentBlocks(data['theoryBlocks']),
          exerciseGroups: _parseExerciseGroups(data['exerciseGroups']),
          exercises: _parseExercises(data['exercises']),
          vocabularyIds: _toListOfString(data['vocabularyIds']),
          grammarTopicIds: _toListOfString(data['grammarTopicIds']),
          createdAt: _parseDateTime(data['createdAt']),
          updatedAt: _parseDateTime(data['updatedAt']),
        );
      }).toList();

      units.sort((a, b) => a.order.compareTo(b.order));
      return units;
    } catch (e) {
      debugPrint('Error loading units from Firebase: $e');
      return [];
    }
  }

  Future<void> saveUnits(List<Unit> units) async {
    try {
      final batch = _firestore.batch();
      for (final unit in units) {
        final docRef = _firestore.collection(_unitsCollection).doc(unit.id);
        batch.set(docRef, unit.toJson(), SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error saving units to Firebase: $e');
      rethrow;
    }
  }

  Future<void> deleteUnit(String id) async {
    try {
      await _firestore.collection(_unitsCollection).doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting unit from Firebase: $e');
      rethrow;
    }
  }

  // ===== HELPERS =====

  CefrLevel _parseCefrLevel(String? level) {
    try {
      return CefrLevel.values.firstWhere(
        (e) => e.name == level?.toLowerCase(),
        orElse: () => CefrLevel.a1,
      );
    } catch (_) {
      return CefrLevel.a1;
    }
  }

  CourseStatus _parseCourseStatus(String? status) {
    try {
      return CourseStatus.values.firstWhere(
        (e) => e.name == status?.toLowerCase(),
        orElse: () => CourseStatus.draft,
      );
    } catch (_) {
      return CourseStatus.draft;
    }
  }

  UnitStatus _parseUnitStatus(String? status) {
    try {
      return UnitStatus.values.firstWhere(
        (e) => e.name == status?.toLowerCase(),
        orElse: () => UnitStatus.draft,
      );
    } catch (_) {
      return UnitStatus.draft;
    }
  }

  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  List<String> _toListOfString(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  List<ContentBlock> _parseContentBlocks(dynamic value) {
    if (value == null || value is! List) return [];
    return value.map((block) {
      if (block is Map<String, dynamic>) {
        return ContentBlock(
          id: block['id'] as String? ?? '',
          type: _parseContentType(block['type'] as String?),
          data: Map<String, dynamic>.from(block['data'] as Map? ?? {}),
          translations: _parseTranslations(block['translations']),
        );
      }

      return ContentBlock(id: '', type: ContentType.text, data: {});
    }).toList();
  }

  ContentType _parseContentType(String? type) {
    try {
      return ContentType.values.firstWhere(
        (e) => e.name == type?.toLowerCase(),
        orElse: () => ContentType.text,
      );
    } catch (_) {
      return ContentType.text;
    }
  }

  List<ExerciseGroup> _parseExerciseGroups(dynamic value) {
    if (value == null || value is! List) return [];
    return value.map((group) {
      if (group is Map<String, dynamic>) {
        return ExerciseGroup(
          id: group['id'] as String? ?? '',
          title: group['title'] as String? ?? '',
          description: group['description'] as String?,
          exerciseIds: _toListOfString(group['exerciseIds']),
        );
      }

      return ExerciseGroup(id: '', title: '', exerciseIds: []);
    }).toList();
  }

  List<Exercise> _parseExercises(dynamic value) {
    if (value == null || value is! List) return [];
    return value.map((exercise) {
      if (exercise is Map<String, dynamic>) {
        return Exercise.fromJson(exercise);
      }
      if (exercise is Map) {
        return Exercise.fromJson(Map<String, dynamic>.from(exercise));
      }
      return Exercise(id: '', type: ExerciseType.singleChoice);
    }).toList();
  }

  Map<String, String> _parseNameTranslations(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (language, name) => MapEntry(language.toString(), name.toString()),
    );
  }

  Map<String, Map<String, dynamic>> _parseTranslations(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (language, translation) => MapEntry(
        language.toString(),
        translation is Map
            ? Map<String, dynamic>.from(translation)
            : <String, dynamic>{},
      ),
    );
  }
}
