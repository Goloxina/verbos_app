import 'package:flutter/material.dart';
import '../../models/media_asset.dart';

/// Selector de recursos multimedia.
///
/// Muestra opciones para añadir URL o seleccionar archivo.
class MediaPicker extends StatefulWidget {
  final MediaAsset? currentMedia;
  final ValueChanged<MediaAsset?> onMediaSelected;

  const MediaPicker({
    super.key,
    this.currentMedia,
    required this.onMediaSelected,
  });

  @override
  State<MediaPicker> createState() => _MediaPickerState();
}

class _MediaPickerState extends State<MediaPicker> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _altTextController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    _altTextController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    final asset = MediaAsset(
      id: 'media-${DateTime.now().millisecondsSinceEpoch}',
      url: url,
      altText: _altTextController.text.trim().isEmpty
          ? null
          : _altTextController.text.trim(),
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
    );

    widget.onMediaSelected(asset);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    _urlController.text = widget.currentMedia?.url ?? '';
    _altTextController.text = widget.currentMedia?.altText ?? '';
    _titleController.text = widget.currentMedia?.title ?? '';

    return AlertDialog(
      title: const Text('Recurso multimedia'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL del recurso',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'Opcional',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _altTextController,
              decoration: const InputDecoration(
                labelText: 'Texto alternativo',
                hintText: 'Descripción para accesibilidad',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onMediaSelected(null);
            Navigator.pop(context);
          },
          child: const Text('Quitar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
