import 'dart:convert';
import 'course_status.dart';
import 'unit_status.dart';
import '../../../core/state/app_state.dart';

/// Modelo de curso.
///
/// Un curso agrupa unidades didácticas con un nivel CEFR común.
class Course {
  final String id;
  String name;
  String? description;
  String? coverImage; // URL o path de la imagen de portada
  CefrLevel level;
  int order;
  CourseStatus status;
  List<String> unitIds; // IDs de las unidades del curso
  DateTime createdAt;
  DateTime updatedAt;

  Course({
    required this.id,
    required this.name,
    this.description,
    this.coverImage,
    this.level = CefrLevel.a1,
    this.order = 0,
    this.status = CourseStatus.draft,
    List<String>? unitIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : unitIds = unitIds ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Course copyWith({
    String? name,
    String? description,
    String? coverImage,
    CefrLevel? level,
    int? order,
    CourseStatus? status,
    List<String>? unitIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      level: level ?? this.level,
      order: order ?? this.order,
      status: status ?? this.status,
      unitIds: unitIds ?? this.unitIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'coverImage': coverImage,
      'level': level.name,
      'order': order,
      'status': status.name,
      'unitIds': unitIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverImage: json['coverImage'] as String?,
      level: CefrLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => CefrLevel.a1,
      ),
      order: json['order'] as int? ?? 0,
      status: CourseStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => CourseStatus.draft,
      ),
      unitIds: (json['unitIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Course && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Course(id: $id, name: $name)';
}
