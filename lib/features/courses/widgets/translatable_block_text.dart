// lib/features/courses/widgets/translatable_block_text.dart

import 'package:flutter/material.dart';
import '../models/content_block.dart';
import '../models/content_type.dart';
import '../providers/lesson_language_provider.dart';
import 'rich_text.dart';

/// Widget que muestra texto traducido desde las traducciones del modelo ContentBlock.
///
/// A diferencia de TranslatableText que busca en archivos JSON, este widget
/// obtiene las traducciones directamente del campo translations del bloque.
class TranslatableBlockText extends StatefulWidget {
  final ContentBlock block;
  final String? style; // 'title' o 'body'
  final TextStyle? titleStyle;
  final TextStyle? bodyStyle;
  final TextAlign? textAlign;
  final int? maxLines;

  const TranslatableBlockText({
    super.key,
    required this.block,
    this.style = 'body',
    this.titleStyle,
    this.bodyStyle,
    this.textAlign,
    this.maxLines,
  });

  @override
  State<TranslatableBlockText> createState() => _TranslatableBlockTextState();
}

class _TranslatableBlockTextState extends State<TranslatableBlockText> {
  String _text = '';
  bool _isLoading = true;
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
    // NO llamar a _loadTranslation() aquí porque el provider aún no está montado.
    // Se cargará en didChangeDependencies.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTranslation();
  }

  @override
  void didUpdateWidget(covariant TranslatableBlockText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block != widget.block) {
      _loadTranslation();
    }
  }

  void _loadTranslation() {
    if (!mounted) return;

    final provider = LessonLanguageProvider.of(context);
    final langCode = provider?.displayLanguageCode ?? 'es';

    // Si el idioma no cambió y ya tenemos texto, no recargar
    if (_lastLanguage == langCode && _text.isNotEmpty && !_isLoading) return;

    // Obtener traducción del modelo
    String result;
    if (langCode == 'es') {
      // Español: usar texto original del bloque
      result = widget.style == 'title'
          ? (widget.block.title ?? widget.block.type.label)
          : (widget.block.data['text'] as String? ?? widget.block.data['content'] as String? ?? '');
    } else {
      // Otro idioma: buscar en las traducciones del bloque
      final blockTranslations = widget.block.translations[langCode];
      if (blockTranslations != null) {
        if (widget.style == 'title') {
          result = blockTranslations['title'] ?? (widget.block.title ?? widget.block.type.label);
        } else {
          // Las traducciones pueden estar en 'data.text', 'text' o 'content'
          result = blockTranslations['data.text'] ?? blockTranslations['text'] ?? blockTranslations['content'] ?? '';
        }
      } else {
        // Sin traducciones para este idioma, usar original
        result = widget.style == 'title'
            ? (widget.block.title ?? widget.block.type.label)
            : (widget.block.data['text'] as String? ?? widget.block.data['content'] as String? ?? '');
      }
    }

    if (!mounted) return;

    setState(() {
      _text = result;
      _isLoading = false;
      _lastLanguage = langCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    final provider = LessonLanguageProvider.of(context);

    // Si el idioma cambió, recargar
    if (provider != null && _lastLanguage != provider.displayLanguageCode) {
      _loadTranslation();
    }

    if (_isLoading) {
      return Text(
        _text.isEmpty ? (widget.style == 'title' ? (widget.block.title ?? widget.block.type.label) : (widget.block.data['text'] as String? ?? widget.block.data['content'] as String? ?? '')) : _text,
        style: widget.style == 'title' ? widget.titleStyle : widget.bodyStyle,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    return RichTextWidget(
      text: _text,
      baseStyle: widget.style == 'title' ? widget.titleStyle : widget.bodyStyle,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
    );
  }
}
