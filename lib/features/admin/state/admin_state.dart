import 'package:flutter/material.dart';
import '../services/vocabulary_service.dart';
import '../models/vocabulary_entry.dart';
import '../models/vocabulary_category.dart';
import '../models/vocabulary_list.dart';

/// Estado local del módulo de administración.
///
/// Gestiona la navegación entre secciones y el estado compartido
/// entre las pantallas del módulo.
class AdminState extends ChangeNotifier {
  int _currentIndex = 0; // 0=Biblioteca, 1=Categorías, 2=Listas
  final VocabularyService _service = VocabularyService();

  int get currentIndex => _currentIndex;
  VocabularyService get service => _service;

  final List<String> titles = [
    'Biblioteca',
    'Categorías',
    'Listas',
  ];

  /// Navega a una sección por índice.
  void navigateTo(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  /// Inicializa el servicio y carga datos.
  Future<void> initialize() async {
    await _service.initialize();
    notifyListeners();
  }

  // ===== ESTADÍSTICAS RÁPIDAS =====

  Map<String, int> get stats {
    final entries = _service.entries;
    return {
      'total': entries.length,
      'approved': entries.where((e) => e.isApproved).length,
      'pending': entries.where((e) => !e.isApproved).length,
      'categories': _service.categories.length,
    };
  }

  // ===== ACCIONES RÁPIDAS — ENTRADAS =====

  Future<void> createEntry(VocabularyEntry entry) async {
    await _service.createEntry(entry);
  }

  Future<void> updateEntry(VocabularyEntry entry) async {
    await _service.updateEntry(entry);
  }

  Future<void> deleteEntry(String id) async {
    await _service.deleteEntry(id);
  }

  // ===== ACCIONES RÁPIDAS — CATEGORÍAS =====

  Future<void> createCategory(VocabularyCategory category) async {
    await _service.createCategory(category);
  }

  Future<void> updateCategory(VocabularyCategory category) async {
    await _service.updateCategory(category);
  }

  Future<void> deleteCategory(String id) async {
    await _service.deleteCategory(id);
  }

  // ===== ACCIONES RÁPIDAS — LISTAS =====

  Future<void> createList(VocabularyList list) async {
    await _service.createList(list);
  }

  Future<void> updateList(VocabularyList list) async {
    await _service.updateList(list);
  }

  Future<void> deleteList(String id) async {
    await _service.deleteList(id);
  }
}
