import 'package:flutter/material.dart';
import '../models/content_block.dart';
import '../models/content_type.dart';
import '../models/media_asset.dart';
import 'widgets/media_picker.dart';

/// Editor de bloques de contenido.
///
/// Muestra un panel con los campos según el tipo de bloque.
class BlockEditor extends StatefulWidget {
  final ContentBlock block;
  final ValueChanged<ContentBlock> onSave;
  final VoidCallback onDelete;

  const BlockEditor({
    super.key,
    required this.block,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<BlockEditor> createState() => _BlockEditorState();
}

class _BlockEditorState extends State<BlockEditor> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late List<TextEditingController> _examplesControllers;
  late Map<String, dynamic> _data;
  MediaAsset? _media;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.block.title ?? '');
    _contentController = TextEditingController(text: widget.block.data['content'] as String? ?? '');
    _examplesControllers = (widget.block.data['examples'] as List<dynamic>?)
            ?.map((e) => TextEditingController(text: e as String))
            .toList() ??
        [];
    _data = Map.from(widget.block.data);
    _media = widget.block.media;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    for (final c in _examplesControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final examples = _examplesControllers.map((c) => c.text.trim()).toList();

    _data = {
      'content': content,
      'examples': examples.where((e) => e.isNotEmpty).toList(),
    };

    final updated = widget.block.copyWith(
      title: title.isEmpty ? null : title,
      data: _data,
      media: _media,
    );

    widget.onSave(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = widget.block.type;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(type.icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Editar: ${type.label}',
                  style: theme.textTheme.titleLarge,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.onDelete,
                  tooltip: 'Eliminar bloque',
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Título
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título (opcional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 16),

            // Campos según tipo
            _buildFieldsForType(theme),

            const SizedBox(height: 16),

            // Multimedia
            Card(
              child: ListTile(
                leading: const Icon(Icons.attach_file),
                title: const Text('Recurso multimedia'),
                subtitle: Text(
                  _media != null ? _media!.url : 'Sin recurso',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final result = await showModalBottomSheet<MediaAsset?>(
                      context: context,
                      builder: (ctx) => MediaPicker(
                        currentMedia: _media,
                        onMediaSelected: (asset) {
                          Navigator.pop(ctx, asset);
                        },
                      ),
                    );
                    if (result != null) {
                      setState(() => _media = result);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Botones
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Guardar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldsForType(ThemeData theme) {
    switch (widget.block.type) {
      case ContentType.text:
      case ContentType.grammar:
      case ContentType.highlight:
        return TextField(
          controller: _contentController,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Contenido',
            hintText: 'Escribe el contenido...',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );

      case ContentType.example:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _contentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Oración',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Traducción (opcional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.vocabulary:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Palabra',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Traducción',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.video:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'URL del vídeo',
                hintText: 'https://...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'URL de la imagen',
                hintText: 'https://...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Texto alternativo',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.dialogue:
        return TextField(
          controller: _contentController,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Diálogo',
            hintText: 'Personaje 1: Hola\nPersonaje 2: ¿Qué tal?',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );

      case ContentType.question:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _contentController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Pregunta',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Sugerencias de respuesta',
                hintText: 'Pista 1, Pista 2...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.comparison:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Columna izquierda',
                hintText: 'Estructura A...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Columna derecha',
                hintText: 'Estructura B...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        );

      case ContentType.situation:
        return TextField(
          controller: _contentController,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Contexto de la situación',
            hintText: 'Describe la situación...',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );

      case ContentType.list:
        return TextField(
          controller: _contentController,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Lista de items',
            hintText: 'Item 1\nItem 2\nItem 3',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );

      case ContentType.table:
        return TextField(
          controller: _contentController,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Tabla (separado por tabs)',
            hintText: 'Columna A\tColumna B\nDato 1\tDato 2',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
    }
  }
}
