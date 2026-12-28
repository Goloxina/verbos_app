/// Estado de un curso.
library;

enum CourseStatus {
  draft,     // Borrador — en edición
  published, // Publicado — visible para estudiantes
  archived,  // Archivado — oculto pero conservado
}

extension CourseStatusX on CourseStatus {
  String get label {
    switch (this) {
      case CourseStatus.draft:
        return 'Borrador';
      case CourseStatus.published:
        return 'Publicado';
      case CourseStatus.archived:
        return 'Archivado';
    }
  }

  String get colorLabel {
    switch (this) {
      case CourseStatus.draft:
        return 'Gris';
      case CourseStatus.published:
        return 'Verde';
      case CourseStatus.archived:
        return 'Azul';
    }
  }
}
