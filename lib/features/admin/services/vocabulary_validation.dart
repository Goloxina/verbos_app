import '../models/vocabulary_entry.dart';

/// Validaciones para entradas de vocabulario.
///
/// Separadas del modelo para mantener la lógica de validación
/// fuera de los datos puros.
class VocabularyValidation {
  /// Valida una entrada completa. Retorna lista de errores.
  static List<String> validate(VocabularyEntry entry) {
    final errors = <String>[];

    // 1. Palabra obligatoria
    if (entry.word.trim().isEmpty) {
      errors.add('La palabra no puede estar vacía.');
    }

    // 2. Longitud mínima de la palabra
    if (entry.word.trim().length > 100) {
      errors.add('La palabra no puede exceder 100 caracteres.');
    }

    // 3. Al menos una traducción obligatoria
    if (entry.translations.isEmpty) {
      errors.add('Debe añadir al menos una traducción.');
    }

    // 4. Al menos un significado obligatorio
    if (entry.meanings.isEmpty) {
      errors.add('Debe añadir al menos un significado.');
    }

    // 5. Traducciones duplicadas del mismo idioma
    final languages = entry.translations.map((t) => t.languageCode).toList();
    if (languages.length != languages.toSet().length) {
      errors.add('No se pueden repetir traducciones del mismo idioma.');
    }

    // 6. Solo una traducción principal por idioma
    for (final lang in languages.toSet()) {
      final primaryCount = entry.translations
          .where((t) => t.languageCode == lang && t.isPrimary)
          .length;
      if (primaryCount > 1) {
        errors.add('Solo puede haber una traducción principal por idioma.');
      }
    }

    // 7. Significados no vacíos
    for (int i = 0; i < entry.meanings.length; i++) {
      if (entry.meanings[i].definition.trim().isEmpty) {
        errors.add('El significado #$i no puede estar vacío.');
      }
    }

    // 8. Ejemplos no vacíos
    for (int i = 0; i < entry.examples.length; i++) {
      if (entry.examples[i].sentence.trim().isEmpty) {
        errors.add('El ejemplo #$i no puede estar vacío.');
      }
    }

    return errors;
  }

  /// Valida si una entrada es válida (sin errores).
  static bool isValid(VocabularyEntry entry) => validate(entry).isEmpty;

  /// Valida una categoría.
  static List<String> validateCategory(String name, String description) {
    final errors = <String>[];

    if (name.trim().isEmpty) {
      errors.add('El nombre de la categoría no puede estar vacío.');
    }

    if (name.trim().length > 50) {
      errors.add('El nombre no puede exceder 50 caracteres.');
    }

    if (description.trim().isEmpty) {
      errors.add('La descripción de la categoría no puede estar vacía.');
    }

    return errors;
  }

  /// Valida una lista de vocabulario.
  static List<String> validateList(String name) {
    final errors = <String>[];

    if (name.trim().isEmpty) {
      errors.add('El nombre de la lista no puede estar vacío.');
    }

    if (name.trim().length > 100) {
      errors.add('El nombre no puede exceder 100 caracteres.');
    }

    return errors;
  }
}
