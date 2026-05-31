import 'package:flutter/material.dart';

class StreakBadge extends StatelessWidget {
  final int streak;
  const StreakBadge({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak <= 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_fire_department, size: 14, color: Colors.orange[400]),
        const SizedBox(width: 4),
        Text('$streak дней', style: TextStyle(fontSize: 12, color: Colors.orange[400])),
      ],
    );
  }
}