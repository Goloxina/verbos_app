// lib/features/courses/widgets/translatable_text.dart

import 'package:flutter/material.dart';
import '../services/translation_service.dart';
import '../providers/lesson_language_provider.dart';
import 'rich_text.dart';

/// Widget de texto que se traduce automáticamente según el idioma seleccionado.
class TranslatableText extends StatefulWidget {
  final String lessonId;
  final String keyName;
  final String defaultText;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  const TranslatableText({
    super.key,
    required this.lessonId,
    required this.keyName,
    required this.defaultText,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  String _translatedText = '';
  bool _isLoading = true;
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTranslations();
  }

  @override
  void didUpdateWidget(covariant TranslatableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId ||
        oldWidget.keyName != widget.keyName ||
        oldWidget.defaultText != widget.defaultText) {
      _loadTranslations();
    }
  }

  Future<void> _loadTranslations() async {
    final service = TranslationService();
    final provider = LessonLanguageProvider.of(context);
    final languageCode = provider?.displayLanguageCode ?? 'ru';

    // Cargar traducciones si no están cargadas
    if (!service.hasTranslations(widget.lessonId)) {
      try {
        await service.loadLessonTranslations(widget.lessonId);
      } catch (e) {
        debugPrint('Error loading translations: $e');
        if (!mounted) return;
        setState(() {
          _translatedText = widget.defaultText;
          _isLoading = false;
          _lastLanguage = languageCode;
        });
        return;
      }
    }

    if (!mounted) return;

    final translated = service.translate(
      widget.lessonId,
      widget.keyName,
      widget.defaultText,
      languageCode: languageCode,
    );

    setState(() {
      _translatedText = translated;
      _isLoading = false;
      _lastLanguage = languageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    final provider = LessonLanguageProvider.of(context);
    
    if (provider == null) {
      debugPrint('WARNING: LessonLanguageProvider not found for key "${widget.keyName}"');
    }

    // Si el idioma cambió, forzar rebuild y recargar traducciones
    if (provider != null && _lastLanguage != provider.displayLanguageCode) {
      setState(() {
        _isLoading = true;
        _lastLanguage = provider.displayLanguageCode;
      });
      _loadTranslations();
      return Text(
        widget.defaultText,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    if (_isLoading) {
      return Text(
        widget.defaultText,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    // Usar RichTextWidget para manejar formato rico
    return RichTextWidget(
      text: _translatedText,
      baseStyle: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
    );
  }
}

/// Widget unificado para mostrar texto traducido con formato enriquecido.
///
/// Este widget unifica la lógica de traducción y formato para usarlo en
/// todas las pantallas de visualización de lecciones.
class TranslatableRichText extends StatefulWidget {
  final String lessonId;
  final String keyName;
  final String defaultText;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  const TranslatableRichText({
    super.key,
    required this.lessonId,
    required this.keyName,
    required this.defaultText,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  @override
  State<TranslatableRichText> createState() => _TranslatableRichTextState();
}

class _TranslatableRichTextState extends State<TranslatableRichText> {
  String _translatedText = '';
  bool _isLoading = true;
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTranslations();
  }

  @override
  void didUpdateWidget(covariant TranslatableRichText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId ||
        oldWidget.keyName != widget.keyName ||
        oldWidget.defaultText != widget.defaultText) {
      _loadTranslations();
    }
  }

  Future<void> _loadTranslations() async {
    final service = TranslationService();
    final provider = LessonLanguageProvider.of(context);
    final languageCode = provider?.displayLanguageCode ?? 'ru';

    // Cargar traducciones si no están cargadas
    if (!service.hasTranslations(widget.lessonId)) {
      try {
        await service.loadLessonTranslations(widget.lessonId);
      } catch (e) {
        debugPrint('Error loading translations: $e');
        if (!mounted) return;
        setState(() {
          _translatedText = widget.defaultText;
          _isLoading = false;
          _lastLanguage = languageCode;
        });
        return;
      }
    }

    if (!mounted) return;

    final translated = service.translate(
      widget.lessonId,
      widget.keyName,
      widget.defaultText,
      languageCode: languageCode,
    );

    setState(() {
      _translatedText = translated;
      _isLoading = false;
      _lastLanguage = languageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    final provider = LessonLanguageProvider.of(context);

    // Si el idioma cambió, forzar rebuild y recargar traducciones
    if (provider != null && _lastLanguage != provider.displayLanguageCode) {
      setState(() {
        _isLoading = true;
        _lastLanguage = provider.displayLanguageCode;
      });
      _loadTranslations();
      return Text(
        widget.defaultText,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    if (_isLoading) {
      return Text(
        widget.defaultText,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    return RichTextWidget(
      text: _translatedText,
      baseStyle: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
    );
  }
}
