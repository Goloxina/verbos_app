import 'package:flutter/material.dart';

class ScoreBar extends StatelessWidget {
  final int score;
  final int total;
  const ScoreBar({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : score / total;
    return Column(
      children: [
        LinearProgressIndicator(value: total == 0 ? null : pct),
        const SizedBox(height: 8),
        Text('Aciertos: $score / $total'),
      ],
    );
  }
}
