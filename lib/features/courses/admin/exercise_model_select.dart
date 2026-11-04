import 'package:flutter/material.dart';
import '../models/exercise_type.dart';

/// Selector de modelo de ejercicio.
///
/// Muestra todos los tipos de ejercicio disponibles para elegir.
class ExerciseModelSelect extends StatelessWidget {
  final ValueChanged<ExerciseType> onSelected;

  const ExerciseModelSelect({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 400),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: ExerciseType.values.map((type) {
          return ListTile(
            leading: Icon(type.icon),
            title: Text(type.label),
            subtitle: Text(_getModelDescription(type)),
            onTap: () => onSelected(type),
          );
        }).toList(),
      ),
    );
  }

  String _getModelDescription(ExerciseType type) {
    switch (type) {
      case ExerciseType.singleChoice:
        return 'Una pregunta con opciones, una correcta';
      case ExerciseType.multipleChoice:
        return 'Una pregunta con varias respuestas correctas';
      case ExerciseType.fillBlanks:
        return 'Completar huecos en una frase';
      case ExerciseType.freeWrite:
        return 'Escribir una respuesta libre';
      case ExerciseType.orderWords:
        return 'Ordenar palabras para formar una frase';
      case ExerciseType.matchElements:
        return 'Relacionar elementos de dos columnas';
      case ExerciseType.classifyElements:
        return 'Clasificar elementos en categorías';
      case ExerciseType.translate:
        return 'Traducir de un idioma a otro';
      case ExerciseType.findErrors:
        return 'Identificar y corregir errores';
      case ExerciseType.transformSentences:
        return 'Transformar frases (afirmativa→negativa, etc.)';
      case ExerciseType.chooseForm:
        return 'Elegir la forma gramatical correcta';
      case ExerciseType.completeFromContext:
        return 'Completar frases usando un contexto';
      case ExerciseType.listenAndRespond:
        return 'Escuchar audio y responder';
      case ExerciseType.identifyImage:
        return 'Identificar elementos mediante imágenes';
      case ExerciseType.pronunciation:
        return 'Ejercicio de pronunciación';
      case ExerciseType.buildSentence:
        return 'Construir frases con palabras dadas';
    }
  }
}
