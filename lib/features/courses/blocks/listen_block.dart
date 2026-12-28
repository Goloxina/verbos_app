// lib/features/courses/blocks/listen_block.dart
//
// Ejercicio de escuchar y escribir.
// Muestra un botón de reproducción de audio y un campo de texto.
// NOTA: Requiere el paquete just_audio o similar para audio real.
// Por ahora, el botón es un placeholder.

import 'package:flutter/material.dart';

import '../models/block.dart';

class ListenBlockWidget extends StatefulWidget {
  final ListenBlock block;

  const ListenBlockWidget(this.block, {super.key});

  @override
  State<ListenBlockWidget> createState() => _ListenBlockWidgetState();
}

class _ListenBlockWidgetState extends State<ListenBlockWidget> {
  final TextEditingController _controller = TextEditingController();
  String? _feedback;
  bool _isCorrect = false;
  bool _hasAnswered = false;
  bool _isPlaying = false;

  void _playAudio() {
    // Placeholder: aquí iría la reproducción real con just_audio
    setState(() {
      _isPlaying = true;
    });
    // Simular reproducción (2 segundos)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  void _checkAnswer() {
    final input = _controller.text.trim().toLowerCase();
    if (input.isEmpty) return;

    final correct = widget.block.correctAnswers.any(
      (answer) => answer.trim().toLowerCase() == input,
    );

    setState(() {
      _feedback = correct
          ? '¡Correcto!'
          : 'Incorrecto. La respuesta es: ${widget.block.correctAnswers.first}';
      _isCorrect = correct;
      _hasAnswered = true;
    });
  }

  void _reset() {
    _controller.clear();
    setState(() {
      _feedback = null;
      _isCorrect = false;
      _hasAnswered = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final block = widget.block;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Row(
              children: [
                Icon(
                  Icons.headphones,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Escucha y escribe',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            // Botón de audio
            Center(
              child: InkWell(
                onTap: _hasAnswered ? null : _playAudio,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: _isPlaying
                        ? SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.primary,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.play_arrow,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _isPlaying ? 'Reproduciendo...' : 'Toca para escuchar',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Pista (si existe)
            if (block.hint != null) ...[
              Text(
                'Pista: ${block.hint}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Campo de texto
            TextField(
              controller: _controller,
              enabled: !_hasAnswered,
              decoration: InputDecoration(
                hintText: '¿Qué escuchaste?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _feedback != null
                        ? (_isCorrect ? Colors.green : Colors.red)
                        : theme.colorScheme.outline,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                suffixIcon: _hasAnswered
                    ? IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _reset,
                        tooltip: 'Reintentar',
                      )
                    : null,
              ),
              onSubmitted: (_) => _checkAnswer(),
            ),
            const SizedBox(height: 12),
            // Botón enviar
            if (!_hasAnswered)
              FilledButton(
                onPressed: _controller.text.trim().isNotEmpty
                    ? _checkAnswer
                    : null,
                child: const Text('Comprobar'),
              ),
            // Feedback
            if (_feedback != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isCorrect
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _isCorrect ? Icons.check_circle : Icons.info,
                      color: _isCorrect ? Colors.green : Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _feedback!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              if (block.explanation != null) ...[
                const SizedBox(height: 8),
                Text(
                  block.explanation!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
