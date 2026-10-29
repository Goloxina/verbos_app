// lib/features/courses/data/lessons_data.dart
//
// Lecciones de ejemplo para probar la estructura.
// Aquí añadiremos más lecciones cuando el modelo esté validado.

import '../models/lesson.dart';
import '../models/block.dart';

/// Devuelve todas las lecciones de ejemplo disponibles.
List<Lesson> getDemoLessons() {
  return [lessonsArticulos];
}

/// ============================================================
/// LECCIÓN 1: Los artículos (el, la, los, las, un, una...)
/// ============================================================
///
/// Esta lección incluye:
/// - Bloque de texto introductorio
/// - Explicación gramatical
/// - Bloque de vocabulario (sustantivos con artículos)
/// - Ejercicio de opción múltiple
/// - Ejercicio de escribir
/// - Ejercicio de emparejar
/// - Ejercicio de ordenar palabras
/// - Bloque de video (placeholder)
///
final Lesson lessonsArticulos = Lesson(
  id: 'lesson-001',
  title: 'Los artículos',
  description: 'Aprende a usar el, la, los, las, un, una, unos, unas.',
  blocks: [
    // --- BLOQUE 1: Texto introductorio ---
    const TextBlock(
      id: 'intro',
      title: 'Bienvenido',
      content:
          'En español, los artículos son palabras que acompañan al sustantivo y nos indican si es masculino o femenino, singular o plural. Vamos a aprender cuáles son y cómo se usan.',
    ),

    // --- BLOQUE 2: Explicación gramatical ---
    GrammarBlock(
      id: 'grammar-articles',
      title: 'Artículos definidos e indefinidos',
      explanation:
          'Los artículos se dividen en dos grupos:\n\n'
          '**Definidos** (el, la, los, las): se usan cuando hablamos de algo específico que ya conocemos.\n\n'
          '**Indefinidos** (un, una, unos, unas): se usan cuando mencionamos algo por primera vez o no es específico.\n\n'
          'Cada artículo concuerda en género (masculino/femenino) y número (singular/plural) con el sustantivo.',
      examples: [
        'El libro es interesante. (libro = masculino, singular, específico)',
        'Una casa grande tiene un jardín. (casa = femenino, singular, no específico)',
        'Los gatos duermen mucho. (gatos = masculino, plural)',
        'Las flores son bonitas. (flores = femenino, plural)',
      ],
    ),

    // --- BLOQUE 3: Vocabulario ---
    VocabularyBlock(
      id: 'vocab-articles',
      title: 'Sustantivos y sus artículos',
      items: [
        VocabularyItem(word: 'libro', translation: 'book', gender: 'm'),
        VocabularyItem(word: 'casa', translation: 'house', gender: 'f'),
        VocabularyItem(word: 'perro', translation: 'dog', gender: 'm'),
        VocabularyItem(word: 'mesa', translation: 'table', gender: 'f'),
        VocabularyItem(word: 'niño', translation: 'boy', gender: 'm'),
        VocabularyItem(word: 'niña', translation: 'girl', gender: 'f'),
        VocabularyItem(word: 'ciudad', translation: 'city', gender: 'f'),
        VocabularyItem(word: 'país', translation: 'country', gender: 'm'),
      ],
    ),

    // --- BLOQUE 4: Ejercicio opción múltiple ---
    MultipleChoiceBlock(
      id: 'mc-1',
      question: '___ casa es grande. (casa = femenino)',
      options: ['El', 'La', 'Los', 'Las'],
      correctIndex: 1,
      explanation:
          '"La" es el artículo definido femenino singular. "Casa" es femenino, así que usamos "la".',
    ),

    MultipleChoiceBlock(
      id: 'mc-2',
      question: '___ perros son simpáticos. (perros = masculino plural)',
      options: ['El', 'La', 'Los', 'Las'],
      correctIndex: 2,
      explanation:
          '"Los" es el artículo definido masculino plural. "Perros" es masculino plural.',
    ),

    MultipleChoiceBlock(
      id: 'mc-3',
      question: 'Quiero comprar ___ coche nuevo. (coche = masculino, no específico)',
      options: ['el', 'un', 'la', 'una'],
      correctIndex: 1,
      explanation:
          '"Un" es el artículo indefinido masculino singular. No sabemos qué coche específico, así que usamos indefinido.',
    ),

    // --- BLOQUE 5: Ejercicio escribir ---
    WriteBlock(
      id: 'write-1',
      prompt: 'Escribe el artículo correcto: "___ mesa es de madera." (mesa = femenino singular)',
      correctAnswers: ['la', 'La'],
      hint: 'Recuerda: mesa es femenino.',
      explanation:
          '"La mesa" — artículo definido femenino singular.',
    ),

    WriteBlock(
      id: 'write-2',
      prompt: 'Escribe el artículo correcto: "___ niños juegan en el parque." (niños = masculino plural)',
      correctAnswers: ['los', 'Los'],
      hint: 'Niños es masculino plural.',
      explanation:
          '"Los niños" — artículo definido masculino plural.',
    ),

    // --- BLOQUE 6: Ejercicio emparejar ---
    MatchBlock(
      id: 'match-1',
      title: 'Une cada sustantivo con su artículo correcto',
      pairs: [
        MatchPair(left: 'gato', right: 'el'),
        MatchPair(left: 'flor', right: 'la'),
        MatchPair(left: 'libros', right: 'los'),
        MatchPair(left: 'ventanas', right: 'las'),
      ],
    ),

    // --- BLOQUE 7: Ejercicio ordenar palabras ---
    OrderBlock(
      id: 'order-1',
      hint: 'Traduce: "The book is interesting."',
      correctOrder: 'el libro es interesante',
      explanation:
          '"El libro es interesante" — orden correcto: artículo + sustantivo + verbo + adjetivo.',
    ),

    OrderBlock(
      id: 'order-2',
      hint: 'Traduce: "The houses are big."',
      correctOrder: 'las casas son grandes',
      explanation:
          '"Las casas son grandes" — artículo femenino plural + sustantivo + verbo + adjetivo.',
    ),

    // --- BLOQUE 8: Bloque de video (placeholder) ---
    const VideoBlock(
      id: 'video-1',
      title: 'Artículos en español — Explicación visual',
      url: 'https://www.youtube.com/embed/dQw4w9WgXcQ',
      description: 'Video explicativo sobre los artículos definidos e indefinidos.',
    ),
  ],
);
