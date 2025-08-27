import 'package:flutter/material.dart';

class HealthScore extends StatelessWidget {
  final int score;
  final int maxScore;

  const HealthScore({
    super.key,
    required this.score,
    this.maxScore = 10,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = score / maxScore;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.health_and_safety, color: Colors.green),
          const SizedBox(width: 8),
          const Text(
            'Health Score',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text('$score/$maxScore'),
          const SizedBox(width: 8),
          Container(
            width: 100,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  color: _getScoreColor(percentage),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 0.8) return Colors.green;
    if (percentage >= 0.6) return Colors.orange;
    return Colors.red;
  }
}
