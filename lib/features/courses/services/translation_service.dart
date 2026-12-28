import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

class TranslationService {
  TranslationService._();

  static final TranslationService _instance = TranslationService._();

  factory TranslationService() => _instance;

  final Map<String, Map<String, dynamic>> _translations = {};

  bool hasTranslations(String lessonId) => _translations.containsKey(lessonId);

  Future<void> loadLessonTranslations(String lessonId) async {
    if (hasTranslations(lessonId)) return;

    try {
      final data = await rootBundle.load(
        'assets/translations/$lessonId.json',
      );
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final jsonText = _decodeJsonAsset(bytes);
      final decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Translation JSON must be an object');
      }
      _translations[lessonId] = decoded;
    } catch (_) {
      _translations[lessonId] = {};
    }
  }

  String translate(
    String lessonId,
    String key,
    String defaultText, {
    required String languageCode,
  }) {
    final entry = _translations[lessonId]?[key];
    if (entry is Map) {
      final translated = entry[languageCode];
      if (translated is String) return translated;
    }
    return defaultText;
  }

  String _decodeJsonAsset(Uint8List bytes) {
    if (bytes.length >= 2 && bytes[0] == 0xff && bytes[1] == 0xfe) {
      final byteData = ByteData.sublistView(bytes, 2);
      final buffer = StringBuffer();
      for (var offset = 0; offset + 1 < byteData.lengthInBytes; offset += 2) {
        buffer.writeCharCode(byteData.getUint16(offset, Endian.little));
      }
      return buffer.toString();
    }
    return utf8.decode(bytes);
  }
}
