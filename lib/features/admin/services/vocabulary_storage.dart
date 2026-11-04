import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/storage_service.dart';
import '../models/vocabulary_entry.dart';
import '../models/vocabulary_category.dart';
import '../models/vocabulary_list.dart';

/// Capa de persistencia para el módulo de administración.
///
/// Esta capa es la única que accede directamente a SharedPreferences.
/// Cuando se implemente el backend Java/Spring/SQL, solo hay que
/// modificar esta clase — el resto del código no cambia.
class VocabularyStorage {
  static const String _entriesKey = 'admin_vocab_entries';
  static const String _categoriesKey = 'admin_vocab_categories';
  static const String _listsKey = 'admin_vocab_lists';

  final StorageService _storage = StorageService();

  // ===== ENTRADAS =====

  Future<void> saveEntries(List<VocabularyEntry> entries) async {
    final data = entries.map((e) => e.toJson()).toList();
    await _storage.saveSetting(_entriesKey, jsonEncode(data));
  }

  Future<List<VocabularyEntry>> loadEntries() async {
    final jsonString = await _storage.readSetting<String>(_entriesKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((e) => VocabularyEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading vocabulary entries: $e');
      return [];
    }
  }

  Future<void> clearEntries() async {
    await _storage.removeSetting(_entriesKey);
  }

  // ===== CATEGORÍAS =====

  Future<void> saveCategories(List<VocabularyCategory> categories) async {
    final data = categories.map((c) => c.toJson()).toList();
    await _storage.saveSetting(_categoriesKey, jsonEncode(data));
  }

  Future<List<VocabularyCategory>> loadCategories() async {
    final jsonString = await _storage.readSetting<String>(_categoriesKey);
    if (jsonString == null || jsonString.isEmpty) {
      // Si no hay categorías guardadas, retornar las predeterminadas
      return defaultCategories();
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((c) => VocabularyCategory.fromJson(c as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading vocabulary categories: $e');
      return defaultCategories();
    }
  }

  Future<void> saveCategoriesDefault(List<VocabularyCategory> categories) async {
    final data = categories.map((c) => c.toJson()).toList();
    await _storage.saveSetting(_categoriesKey, jsonEncode(data));
  }

  // ===== LISTAS =====

  Future<void> saveLists(List<VocabularyList> lists) async {
    final data = lists.map((l) => l.toJson()).toList();
    await _storage.saveSetting(_listsKey, jsonEncode(data));
  }

  Future<List<VocabularyList>> loadLists() async {
    final jsonString = await _storage.readSetting<String>(_listsKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((l) => VocabularyList.fromJson(l as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading vocabulary lists: $e');
      return [];
    }
  }

  Future<void> clearLists() async {
    await _storage.removeSetting(_listsKey);
  }
}
