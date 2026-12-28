/// Estado de una unidad didáctica.
library;

enum UnitStatus {
  draft,     // Borrador — en edición
  published, // Publicado — visible para estudiantes
  archived,  // Archivado — oculto pero conservado
}

extension UnitStatusX on UnitStatus {
  String get label {
    switch (this) {
      case UnitStatus.draft:
        return 'Borrador';
      case UnitStatus.published:
        return 'Publicado';
      case UnitStatus.archived:
        return 'Archivado';
    }
  }
}
