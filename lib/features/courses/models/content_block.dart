import 'content_type.dart';
import 'media_asset.dart';

/// Bloque de contenido para explicación inductiva y resumen gramatical.
///
/// Cada tipo de bloque tiene sus propios campos en [data].
/// Los campos comunes (id, type, order, title) se comparten entre todos.
class ContentBlock {
  final String id;
  final ContentType type;
  int order;
  String? title;
  Map<String, dynamic> data; // Datos específicos según tipo
  Map<String, Map<String, dynamic>> translations;
  MediaAsset? media;
  bool enabled;

  ContentBlock({
    required this.id,
    required this.type,
    this.order = 0,
    this.title,
    Map<String, dynamic>? data,
    Map<String, Map<String, dynamic>>? translations,
    this.media,
    this.enabled = true,
  })  : data = data ?? {},
        translations = translations ?? {};

  ContentBlock copyWith({
    String? id,
    ContentType? type,
    int? order,
    String? title,
    Map<String, dynamic>? data,
    Map<String, Map<String, dynamic>>? translations,
    MediaAsset? media,
    bool? enabled,
  }) {
    return ContentBlock(
      id: id ?? this.id,
      type: type ?? this.type,
      order: order ?? this.order,
      title: title ?? this.title,
      data: data ?? this.data,
      translations: translations ?? this.translations,
      media: media ?? this.media,
      enabled: enabled ?? this.enabled,
    );
  }

  static Map<String, Map<String, dynamic>> _parseTranslations(
    dynamic value,
  ) {
    if (value is! Map) return {};
    return value.map(
      (language, translation) => MapEntry(
        language.toString(),
        translation is Map
            ? Map<String, dynamic>.from(translation)
            : <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'order': order,
      'title': title,
      'data': data,
      'translations': translations,
      'media': media?.toJson(),
      'enabled': enabled,
    };
  }

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return ContentBlock(
      id: json['id'] as String,
      type: ContentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ContentType.text,
      ),
      order: json['order'] as int? ?? 0,
      title: json['title'] as String?,
      data: (json['data'] as Map<String, dynamic>?) ?? {},
      translations: _parseTranslations(json['translations']),
      media: json['media'] != null
          ? MediaAsset.fromJson(json['media'] as Map<String, dynamic>)
          : null,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentBlock && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ContentBlock(id: $id, type: $type)';
}
