// lib/features/courses/blocks/write_block.dart
//
// Ejercicio de escribir respuesta.
// Muestra una pista/instrucción y un campo de texto.
// Valida la respuesta con flexibilidad (ignora mayúsculas/minúsculas).

import 'package:flutter/material.dart';
import '../models/block.dart';

class WriteBlockWidget extends StatefulWidget {
  final WriteBlock block;

  const WriteBlockWidget(this.block, {super.key});

  @override
  State<WriteBlockWidget> createState() => _WriteBlockWidgetState();
}

class _WriteBlockWidgetState extends State<WriteBlockWidget> {
  final TextEditingController _controller = TextEditingController();
  String? _feedback;
  bool _isCorrect = false;
  bool _hasAnswered = false;

  void _checkAnswer() {
    final input = _controller.text.trim().toLowerCase();
    if (input.isEmpty) return;

    final correct = widget.block.correctAnswers
        .any((answer) => answer.trim().toLowerCase() == input);

    setState(() {
      _feedback = correct ? '¡Correcto!' : 'Incorrecto. La respuesta es: ${widget.block.correctAnswers.first}';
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
                  Icons.edit,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Escribe la respuesta',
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
            // Pregunta/prompt
            Text(
              block.prompt,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            // Pista (si existe)
            if (block.hint != null) ...[
              const SizedBox(height: 8),
              Text(
                'Pista: ${block.hint}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Campo de texto
            TextField(
              controller: _controller,
              enabled: !_hasAnswered,
              decoration: InputDecoration(
                hintText: 'Escribe tu respuesta...',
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
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                  ),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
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
            // Botón enviar (solo si no ha respondido)
            if (!_hasAnswered)
              FilledButton(
                onPressed: _controller.text.trim().isNotEmpty ? _checkAnswer : null,
                child: const Text('Comprobar'),
              ),
            // Feedback
            if (_feedback != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isCorrect
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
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
              // Explicación (si existe)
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
