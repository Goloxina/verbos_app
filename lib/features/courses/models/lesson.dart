// lib/features/courses/models/lesson.dart
//
// Una lección es una lista ordenada de bloques modulares.
// No hay jerarquía compleja: lecciones sueltas con bloques internos flexibles.

import 'block.dart';

/// Estado de una lección para el progreso del usuario.
enum LessonStatus {
  locked,     // No disponible (sin usar en MVP inicial)
  available,  // Disponible para iniciar
  inProgress, // El usuario ha empezado pero no ha terminado
  completed,  // Completada
}

/// Representa una lección completa.
class Lesson {
  final String id;
  final String title;
  final String? description; // Breve descripción
  final List<Block> blocks; // Secuencia de bloques modulares

  const Lesson({
    required this.id,
    required this.title,
    this.description,
    required this.blocks,
  });

  /// Número total de bloques de ejercicio (no explicaciones ni videos).
  int get exerciseCount => blocks.where((b) => b.type == BlockType.multipleChoice ||
      b.type == BlockType.write ||
      b.type == BlockType.match ||
      b.type == BlockType.listen ||
      b.type == BlockType.order).length;

  /// Número total de bloques.
  int get blockCount => blocks.length;

  /// Copia de la lección con estado modificado.
  Lesson copyWithStatus(LessonStatus status) {
    return Lesson(
      id: id,
      title: title,
      description: description,
      blocks: blocks,
    );
  }
}
