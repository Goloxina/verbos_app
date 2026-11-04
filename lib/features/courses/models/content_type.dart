import 'package:flutter/material.dart';

/// Tipo de bloque de contenido (para explicación inductiva y resumen gramatical).

enum ContentType {
  text,           // Texto libre
  grammar,        // Explicación gramatical
  video,          // Vídeo
  image,          // Imagen
  vocabulary,     // Lista de vocabulario
  example,        // Ejemplo contextualizado
  dialogue,       // Diálogo
  question,       // Pregunta de reflexión
  comparison,     // Comparación
  situation,      // Situación contextualizada
  highlight,      // Cuadro destacado
  list,           // Lista
  table,          // Tabla
}

extension ContentTypeX on ContentType {
  String get label {
    switch (this) {
      case ContentType.text:
        return 'Texto';
      case ContentType.grammar:
        return 'Explicación gramatical';
      case ContentType.video:
        return 'Vídeo';
      case ContentType.image:
        return 'Imagen';
      case ContentType.vocabulary:
        return 'Vocabulario';
      case ContentType.example:
        return 'Ejemplo';
      case ContentType.dialogue:
        return 'Diálogo';
      case ContentType.question:
        return 'Pregunta de reflexión';
      case ContentType.comparison:
        return 'Comparación';
      case ContentType.situation:
        return 'Situación';
      case ContentType.highlight:
        return 'Cuadro destacado';
      case ContentType.list:
        return 'Lista';
      case ContentType.table:
        return 'Tabla';
    }
  }

  IconData get icon {
    switch (this) {
      case ContentType.text:
        return Icons.text_fields;
      case ContentType.grammar:
        return Icons.menu_book;
      case ContentType.video:
        return Icons.videocam;
      case ContentType.image:
        return Icons.image;
      case ContentType.vocabulary:
        return Icons.translate;
      case ContentType.example:
        return Icons.format_quote;
      case ContentType.dialogue:
        return Icons.chat_bubble;
      case ContentType.question:
        return Icons.help_outline;
      case ContentType.comparison:
        return Icons.compare_arrows;
      case ContentType.situation:
        return Icons.event;
      case ContentType.highlight:
        return Icons.highlight;
      case ContentType.list:
        return Icons.format_list_bulleted;
      case ContentType.table:
        return Icons.table_chart;
    }
  }
}
