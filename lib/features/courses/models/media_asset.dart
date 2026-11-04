/// Modelo de recurso multimedia.
///
/// Puede asociarse a bloques de contenido o ejercicios.
class MediaAsset {
  final String id;
  final String url; // URL o path local
  String? altText;  // Texto alternativo
  String? title;
  String? description;

  MediaAsset({
    required this.id,
    required this.url,
    this.altText,
    this.title,
    this.description,
  });

  MediaAsset copyWith({
    String? id,
    String? url,
    String? altText,
    String? title,
    String? description,
  }) {
    return MediaAsset(
      id: id ?? this.id,
      url: url ?? this.url,
      altText: altText ?? this.altText,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'altText': altText,
      'title': title,
      'description': description,
    };
  }

  factory MediaAsset.fromJson(Map<String, dynamic> json) {
    return MediaAsset(
      id: json['id'] as String,
      url: json['url'] as String,
      altText: json['altText'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaAsset && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
