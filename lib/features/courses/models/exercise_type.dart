import 'package:flutter/material.dart';

/// Tipos de ejercicio.
///
/// Este enum es extensible: para añadir un nuevo modelo,
/// solo hay que agregar una entrada aquí y crear su editor.
enum ExerciseType {
  singleChoice,       // Selección de una respuesta
  multipleChoice,     // Selección de varias respuestas
  fillBlanks,         // Completar huecos
  freeWrite,          // Escribir respuesta libre
  orderWords,         // Ordenar palabras
  matchElements,      // Relacionar elementos
  classifyElements,   // Clasificar en categorías
  translate,          // Traducir
  findErrors,         // Identificar errores
  transformSentences, // Transformar frases
  chooseForm,         // Elegir forma gramatical
  completeFromContext,// Completar desde contexto
  listenAndRespond,   // Escuchar y responder
  identifyImage,      // Identificar con imágenes
  pronunciation,      // Pronunciación
  buildSentence,      // Construcción de frases
}

extension ExerciseTypeX on ExerciseType {
  String get label {
    switch (this) {
      case ExerciseType.singleChoice:
        return 'Selección de una respuesta';
      case ExerciseType.multipleChoice:
        return 'Selección de varias respuestas';
      case ExerciseType.fillBlanks:
        return 'Completar huecos';
      case ExerciseType.freeWrite:
        return 'Escribir respuesta libre';
      case ExerciseType.orderWords:
        return 'Ordenar palabras';
      case ExerciseType.matchElements:
        return 'Relacionar elementos';
      case ExerciseType.classifyElements:
        return 'Clasificar elementos';
      case ExerciseType.translate:
        return 'Traducir';
      case ExerciseType.findErrors:
        return 'Identificar errores';
      case ExerciseType.transformSentences:
        return 'Transformar frases';
      case ExerciseType.chooseForm:
        return 'Elegir forma gramatical';
      case ExerciseType.completeFromContext:
        return 'Completar desde contexto';
      case ExerciseType.listenAndRespond:
        return 'Escuchar y responder';
      case ExerciseType.identifyImage:
        return 'Identificar con imágenes';
      case ExerciseType.pronunciation:
        return 'Pronunciación';
      case ExerciseType.buildSentence:
        return 'Construcción de frases';
    }
  }

  IconData get icon {
    switch (this) {
      case ExerciseType.singleChoice:
        return Icons.check_circle_outline;
      case ExerciseType.multipleChoice:
        return Icons.multiline_chart;
      case ExerciseType.fillBlanks:
        return Icons.text_fields;
      case ExerciseType.freeWrite:
        return Icons.edit;
      case ExerciseType.orderWords:
        return Icons.swap_horiz;
      case ExerciseType.matchElements:
        return Icons.link;
      case ExerciseType.classifyElements:
        return Icons.category;
      case ExerciseType.translate:
        return Icons.translate;
      case ExerciseType.findErrors:
        return Icons.bug_report;
      case ExerciseType.transformSentences:
        return Icons.transform;
      case ExerciseType.chooseForm:
        return Icons.format_shapes;
      case ExerciseType.completeFromContext:
        return Icons.format_quote;
      case ExerciseType.listenAndRespond:
        return Icons.audiotrack;
      case ExerciseType.identifyImage:
        return Icons.image;
      case ExerciseType.pronunciation:
        return Icons.mic;
      case ExerciseType.buildSentence:
        return Icons.build;
    }
  }
}
