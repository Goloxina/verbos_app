import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/vocabulary_entry.dart';
import '../models/vocabulary_category.dart';
import '../models/vocabulary_list.dart';
import '../services/vocabulary_storage.dart';
import '../services/vocabulary_validation.dart';

/// Servicio principal del módulo de administración.
///
/// Orquesta las operaciones de negocio: CRUD, búsqueda, filtros,
/// ordenación. No accede directamente a SharedPreferences — delega
/// en [VocabularyStorage].
class VocabularyService extends ChangeNotifier {
  final VocabularyStorage _storage = VocabularyStorage();

  // Estado interno (no expuesto directamente)
  List<VocabularyEntry> _entries = [];
  List<VocabularyCategory> _categories = [];
  List<VocabularyList> _lists = [];

  // ===== INICIALIZACIÓN =====

  /// Carga todos los datos desde almacenamiento.
  Future<void> initialize() async {
    _entries = await _storage.loadEntries();
    _categories = await _storage.loadCategories();
    _lists = await _storage.loadLists();
    notifyListeners();
  }

  // ===== GETTERS =====

  List<VocabularyEntry> get entries => List.unmodifiable(_entries);
  List<VocabularyCategory> get categories => List.unmodifiable(_categories);
  List<VocabularyList> get lists => List.unmodifiable(_lists);

  int get entryCount => _entries.length;
  int get categoryCount => _categories.length;
  int get listCount => _lists.length;

  // ===== CRUD: ENTRADAS =====

  /// Crea una nueva entrada.
  Future<VocabularyEntry> createEntry(VocabularyEntry entry) async {
    final errors = VocabularyValidation.validate(entry);
    if (errors.isNotEmpty) {
      debugPrint('Validación fallida al crear entrada: $errors');
      throw Exception('Validación fallida: ${errors.join(', ')}');
    }

    _entries.add(entry);
    await _persistEntries();
    notifyListeners();
    return entry;
  }

  /// Actualiza una entrada existente.
  Future<void> updateEntry(VocabularyEntry entry) async {
    final errors = VocabularyValidation.validate(entry);
    if (errors.isNotEmpty) {
      debugPrint('Validación fallida al actualizar entrada: $errors');
      throw Exception('Validación fallida: ${errors.join(', ')}');
    }

    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index == -1) {
      throw Exception('Entrada no encontrada: ${entry.id}');
    }

    _entries[index] = entry;
    await _persistEntries();
    notifyListeners();
  }

  /// Elimina una entrada por ID.
  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _persistEntries();
    notifyListeners();
  }

  /// Obtiene una entrada por ID.
  VocabularyEntry? getEntry(String id) {
    try {
      return _entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // ===== CRUD: CATEGORÍAS =====

  /// Guarda las categorías (incluye las predeterminadas si está vacío).
  Future<void> saveCategories() async {
    await _storage.saveCategoriesDefault(_categories);
    notifyListeners();
  }

  /// Crea una nueva categoría.
  Future<void> createCategory(VocabularyCategory category) async {
    _categories.add(category);
    await saveCategories();
  }

  /// Actualiza una categoría.
  Future<void> updateCategory(VocabularyCategory category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) {
      throw Exception('Categoría no encontrada: ${category.id}');
    }
    _categories[index] = category;
    await saveCategories();
  }

  /// Elimina una categoría.
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    await saveCategories();
  }

  // ===== CRUD: LISTAS =====

  /// Crea una nueva lista.
  Future<VocabularyList> createList(VocabularyList list) async {
    _lists.add(list);
    await _persistLists();
    notifyListeners();
    return list;
  }

  /// Actualiza una lista.
  Future<void> updateList(VocabularyList list) async {
    final index = _lists.indexWhere((l) => l.id == list.id);
    if (index == -1) {
      throw Exception('Lista no encontrada: ${list.id}');
    }
    _lists[index] = list;
    await _persistLists();
    notifyListeners();
  }

  /// Elimina una lista.
  Future<void> deleteList(String id) async {
    _lists.removeWhere((l) => l.id == id);
    await _persistLists();
    notifyListeners();
  }

  /// Obtiene una lista por ID.
  VocabularyList? getList(String id) {
    try {
      return _lists.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  // ===== BÚSQUEDA =====

  /// Busca entradas por palabra clave.
  ///
  /// Busca en: palabra, traducciones, significados, ejemplos, notas, tags.
  List<VocabularyEntry> search(String query) {
    if (query.trim().isEmpty) return _entries;

    final q = query.toLowerCase().trim();
    return _entries.where((entry) {
      // Palabra
      if (entry.word.toLowerCase().contains(q)) return true;

      // Traducciones
      for (final t in entry.translations) {
        if (t.text.toLowerCase().contains(q)) return true;
      }

      // Significados
      for (final m in entry.meanings) {
        if (m.definition.toLowerCase().contains(q)) return true;
      }

      // Ejemplos
      for (final e in entry.examples) {
        if (e.sentence.toLowerCase().contains(q)) return true;
        if (e.translation?.toLowerCase().contains(q) ?? false) return true;
      }

      // Notas
      if (entry.notes?.toLowerCase().contains(q) ?? false) return true;

      // Tags
      for (final tag in entry.tags) {
        if (tag.toLowerCase().contains(q)) return true;
      }

      return false;
    }).toList();
  }

  // ===== FILTROS =====

  /// Filtra entradas por múltiples criterios.
  List<VocabularyEntry> filter({
    PartOfSpeech? partOfSpeech,
    Gender? gender,
    CefrLevel? level,
    String? categoryId,
    bool? isApproved,
    WordRegister? register,
    List<String>? tags,
  }) {
    return _entries.where((entry) {
      if (partOfSpeech != null && entry.partOfSpeech != partOfSpeech) return false;
      if (gender != null && entry.gender != gender) return false;
      if (level != null && entry.level != level) return false;
      if (categoryId != null && entry.categoryId != categoryId) return false;
      if (isApproved != null && entry.isApproved != isApproved) return false;
      if (register != null && entry.register != register) return false;
      if (tags != null && tags.isNotEmpty) {
        final hasAllTags = tags.every((t) => entry.tags.contains(t));
        if (!hasAllTags) return false;
      }
      return true;
    }).toList();
  }

  /// Combina búsqueda + filtros.
  List<VocabularyEntry> searchAndFilter({
    String? query,
    PartOfSpeech? partOfSpeech,
    Gender? gender,
    CefrLevel? level,
    String? categoryId,
    bool? isApproved,
    WordRegister? register,
    List<String>? tags,
  }) {
    var results = search(query ?? '');
    results = filter(
      partOfSpeech: partOfSpeech,
      gender: gender,
      level: level,
      categoryId: categoryId,
      isApproved: isApproved,
      register: register,
      tags: tags,
    );
    return results;
  }

  // ===== ORDENACIÓN =====

  /// Ordena entradas por diferentes criterios.
  List<VocabularyEntry> sortBy({
    SortBy sortBy = SortBy.word,
    SortOrder sortOrder = SortOrder.ascending,
  }) {
    final sorted = List<VocabularyEntry>.from(_entries);
    sorted.sort((a, b) {
      int result;
      switch (sortBy) {
        case SortBy.word:
          result = a.word.compareTo(b.word);
          break;
        case SortBy.level:
          result = a.level.index.compareTo(b.level.index);
          break;
        case SortBy.createdAt:
          result = a.createdAt.compareTo(b.createdAt);
          break;
        case SortBy.updatedAt:
          result = a.updatedAt.compareTo(b.updatedAt);
          break;
        case SortBy.partOfSpeech:
          result = a.partOfSpeech.name.compareTo(b.partOfSpeech.name);
          break;
        case SortBy.approval:
          result = (a.isApproved ? 1 : 0).compareTo(b.isApproved ? 1 : 0);
          break;
      }
      return sortOrder == SortOrder.ascending ? result : -result;
    });
    return sorted;
  }

  // ===== CONTADORES =====

  /// Cuenta entradas por nivel CEFR.
  Map<CefrLevel, int> countByLevel() {
    final counts = <CefrLevel, int>{};
    for (final level in CefrLevel.values) {
      counts[level] = _entries.where((e) => e.level == level).length;
    }
    return counts;
  }

  /// Cuenta entradas por tipo gramatical.
  Map<PartOfSpeech, int> countByPartOfSpeech() {
    final counts = <PartOfSpeech, int>{};
    for (final pos in PartOfSpeech.values) {
      counts[pos] = _entries.where((e) => e.partOfSpeech == pos).length;
    }
    return counts;
  }

  /// Cuenta entradas aprobadas vs pendientes.
  Map<String, int> countByApproval() {
    return {
      'approved': _entries.where((e) => e.isApproved).length,
      'pending': _entries.where((e) => !e.isApproved).length,
    };
  }

  // ===== PERSISTENCIA INTERNA =====

  Future<void> _persistEntries() async {
    await _storage.saveEntries(_entries);
  }

  Future<void> _persistLists() async {
    await _storage.saveLists(_lists);
  }
}

// ===== ENUMS DE ORDENACIÓN =====

enum SortBy { word, level, createdAt, updatedAt, partOfSpeech, approval }
enum SortOrder { ascending, descending }
