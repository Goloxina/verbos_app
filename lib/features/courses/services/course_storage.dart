import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/storage_service.dart';
import '../models/course.dart';
import '../models/unit.dart';

/// Servicio de persistencia para el módulo de cursos.
///
/// Esta capa es la única que accede directamente a SharedPreferences.
/// Cuando se implemente el backend Java/Spring/SQL, solo hay que
/// modificar esta clase — el resto del código no cambia.
class CourseStorage {
  static const String _coursesKey = 'courses_data_courses';
  static const String _unitsKey = 'courses_data_units';

  final StorageService _storage = StorageService();

  // ===== CURSOS =====

  Future<void> saveCourses(List<Course> courses) async {
    final data = courses.map((c) => c.toJson()).toList();
    await _storage.saveSetting(_coursesKey, jsonEncode(data));
  }

  Future<List<Course>> loadCourses() async {
    final jsonString = await _storage.readSetting<String>(_coursesKey);
    debugPrint('[CourseStorage] KEY=$_coursesKey VALUE=$jsonString');
    if (jsonString == null || jsonString.isEmpty) {
      debugPrint('[CourseStorage] No courses found in storage');
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final courses = jsonList
          .map((c) => Course.fromJson(c as Map<String, dynamic>))
          .toList();
      debugPrint('[CourseStorage] Loaded ${courses.length} courses');
      return courses;
    } catch (e) {
      debugPrint('Error loading courses: $e');
      return [];
    }
  }

  Future<void> clearCourses() async {
    await _storage.removeSetting(_coursesKey);
  }

  // ===== UNIDADES =====

  Future<void> saveUnits(List<Unit> units) async {
    final data = units.map((u) => u.toJson()).toList();
    await _storage.saveSetting(_unitsKey, jsonEncode(data));
  }

  Future<List<Unit>> loadUnits() async {
    final jsonString = await _storage.readSetting<String>(_unitsKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((u) => Unit.fromJson(u as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading units: $e');
      return [];
    }
  }

  Future<void> clearUnits() async {
    await _storage.removeSetting(_unitsKey);
  }
}
