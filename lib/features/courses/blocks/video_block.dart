// lib/features/courses/blocks/video_block.dart
//
// Bloque de video.
// Muestra un video embebido (YouTube, Vimeo, etc.) con título y descripción.
//
// NOTA: Para videos reales necesitas el paquete youtube_player_flutter.
// Por ahora mostramos un placeholder visual.

import 'package:flutter/material.dart';
import '../models/block.dart';

class VideoBlockWidget extends StatelessWidget {
  final VideoBlock block;

  const VideoBlockWidget(this.block, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLocalUrl = block.url.startsWith('assets/') ||
        block.url.startsWith('file://');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono y título
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  block.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            if (block.description != null) ...[
              const SizedBox(height: 8),
              Text(
                block.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Placeholder del video
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_arrow,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isLocalUrl
                          ? 'Reproduciendo video local...'
                          : 'Video: ${block.url}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Para videos reales, instala el paquete\n'
                      'youtube_player_flutter',
                      style: TextStyle(fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
