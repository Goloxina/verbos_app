// lib/features/courses/models/block.dart
//
// Define los tipos de bloque que pueden existir dentro de una lección.
// Cada bloque es una pieza modular: explicación, video, ejercicio, etc.

/// Tipos de bloque disponibles en una lección.
enum BlockType {
  grammar,      // Explicación gramatical con texto y ejemplos
  video,        // Video con URL y controles
  vocabulary,   // Lista de palabras con traducción
  multipleChoice, // Opción múltiple (4 opciones, 1 correcta)
  write,        // Escribir respuesta (validación flexible)
  match,        // Emparejar dos columnas
  listen,       // Escuchar audio y escribir
  order,        // Ordenar palabras para formar frase
  text,         // Texto libre (contenido informativo)
}

/// Clase base para todos los bloques.
abstract class Block {
  final String id;
  final BlockType type;

  const Block({required this.id, required this.type});
}

// ============================================================
// Bloque de explicación gramatical
// ============================================================

class GrammarBlock extends Block {
  final String title;
  final String explanation; // Texto con la explicación
  final List<String> examples; // Ejemplos de uso

  const GrammarBlock({
    required super.id,
    required this.title,
    required this.explanation,
    this.examples = const [],
  }) : super(type: BlockType.grammar);
}

// ============================================================
// Bloque de video
// ============================================================

class VideoBlock extends Block {
  final String title;
  final String url; // URL del video (YouTube, Vimeo, o archivo local)
  final String? description; // Descripción opcional del video

  const VideoBlock({
    required super.id,
    required this.title,
    required this.url,
    this.description,
  }) : super(type: BlockType.video);
}

// ============================================================
// Bloque de vocabulario
// ============================================================

class VocabularyItem {
  final String word;
  final String translation;
  final String? example; // Ejemplo de uso (opcional)
  final String? gender; // "m" o "f" para artículos (opcional)

  const VocabularyItem({
    required this.word,
    required this.translation,
    this.example,
    this.gender,
  });
}

class VocabularyBlock extends Block {
  final String title;
  final List<VocabularyItem> items;

  const VocabularyBlock({
    required super.id,
    required this.title,
    required this.items,
  }) : super(type: BlockType.vocabulary);
}

// ============================================================
// Bloque de ejercicio: opción múltiple
// ============================================================

class MultipleChoiceBlock extends Block {
  final String question; // Pregunta o frase con hueco
  final List<String> options; // Opciones (al menos 3)
  final int correctIndex; // Índice de la respuesta correcta (0-based)
  final String? explanation; // Explicación tras responder

  const MultipleChoiceBlock({
    required super.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  }) : super(type: BlockType.multipleChoice);
}

// ============================================================
// Bloque de ejercicio: escribir respuesta
// ============================================================

class WriteBlock extends Block {
  final String prompt; // Pista o instrucción
  final List<String> correctAnswers; // Respuestas válidas (flexible)
  final String? hint; // Pista opcional
  final String? explanation; // Explicación tras responder

  const WriteBlock({
    required super.id,
    required this.prompt,
    required this.correctAnswers,
    this.hint,
    this.explanation,
  }) : super(type: BlockType.write);
}

// ============================================================
// Bloque de ejercicio: emparejar columnas
// ============================================================

class MatchPair {
  final String left; // Elemento columna izquierda
  final String right; // Elemento columna derecha (correcto)

  const MatchPair({required this.left, required this.right});
}

class MatchBlock extends Block {
  final String title;
  final List<MatchPair> pairs; // Mínimo 3 pares

  const MatchBlock({
    required super.id,
    required this.title,
    required this.pairs,
  }) : super(type: BlockType.match);
}

// ============================================================
// Bloque de ejercicio: escuchar y escribir
// ============================================================

class ListenBlock extends Block {
  final String audioUrl; // URL del audio o ruta de archivo local
  final List<String> correctAnswers; // Respuestas válidas
  final String? hint; // Pista opcional
  final String? explanation; // Explicación tras responder

  const ListenBlock({
    required super.id,
    required this.audioUrl,
    required this.correctAnswers,
    this.hint,
    this.explanation,
  }) : super(type: BlockType.listen);
}

// ============================================================
// Bloque de ejercicio: ordenar palabras
// ============================================================

class OrderBlock extends Block {
  final String hint; // Pista o traducción de la frase
  final String correctOrder; // Frase correcta (palabras separadas por espacio)
  final String? explanation; // Explicación tras completar

  const OrderBlock({
    required super.id,
    required this.hint,
    required this.correctOrder,
    this.explanation,
  }) : super(type: BlockType.order);
}

// ============================================================
// Bloque de texto libre
// ============================================================

class TextBlock extends Block {
  final String title;
  final String content; // Texto a mostrar

  const TextBlock({
    required super.id,
    required this.title,
    required this.content,
  }) : super(type: BlockType.text);
}
