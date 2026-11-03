import 'package:flutter/material.dart';

enum OptionState { neutral, correct, wrong }

class OptionCard extends StatelessWidget {
  final String text;
  final OptionState state;
  final VoidCallback onTap;
  const OptionCard({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget? overlay;
    switch (state) {
      case OptionState.correct:
        bg = Colors.green.withValues(alpha: 0.25);
        overlay = const Icon(Icons.check_circle, size: 40);
        break;
      case OptionState.wrong:
        bg = Colors.red.withValues(alpha: 0.25);
        overlay = const Icon(Icons.close, size: 40);
        break;
      case OptionState.neutral:
        bg = Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.25);
        overlay = null;
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: state == OptionState.neutral
              ? Colors.black12
              : Colors.transparent,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (overlay != null)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: 1,
                child: overlay,
              ),
          ],
        ),
      ),
    );
  }
}
