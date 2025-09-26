// lib/core/models/direction.dart
enum Direction {
  esToEn, // Español → Inglés
  enToEs, // Inglés → Español

  // Reservados por si activas el “modo diccionario” más adelante:
  esToDef, // Español → Definición (ES)
  defToEs, // Definición (ES) → Español
}

extension DirectionX on Direction {
  bool get isEsToEn  => this == Direction.esToEn;
  bool get isEnToEs  => this == Direction.enToEs;
  bool get isEsToDef => this == Direction.esToDef;
  bool get isDefToEs => this == Direction.defToEs;

  Direction get reversed => switch (this) {
    Direction.esToEn  => Direction.enToEs,
    Direction.enToEs  => Direction.esToEn,
    Direction.esToDef => Direction.defToEs,
    Direction.defToEs => Direction.esToDef,
  };
}
