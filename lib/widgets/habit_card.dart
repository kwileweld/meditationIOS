import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class HabitCard extends StatelessWidget {
  final int id;
  final String name;
  final String iconName;
  final String colorHex;
  final bool isCompleted;
  final int streak;
  final VoidCallback onToggle;

  const HabitCard({
    super.key,
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
    required this.isCompleted,
    required this.streak,
    required this.onToggle,
  });

  IconData _getIcon() {
    const icons = {
      'water': Icons.water_drop_rounded,
      'book': Icons.menu_book_rounded,
      'sport': Icons.fitness_center_rounded,
      'meditate': Icons.self_improvement_rounded,
      'walk': Icons.directions_walk_rounded,
      'sleep': Icons.bedtime_rounded,
      'food': Icons.restaurant_rounded,
      'pill': Icons.medication_rounded,
      'star': Icons.star_rounded,
    };
    return icons[iconName] ?? Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isCompleted ? AppTheme.accentGreen.withOpacity(0.1) : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted ? AppTheme.accentGreen : AppTheme.primaryColor.withOpacity(0.1),
            width: isCompleted ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.accentGreen.withOpacity(0.15) : color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getIcon(), color: isCompleted ? AppTheme.accentGreen : color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted ? AppTheme.accentGreen : AppTheme.textPrimary,
                    ),
                  ),
                  if (streak > 0)
                    Row(
                      children: [
                        Icon(Icons.local_fire_department, size: 14, color: Colors.deepOrange),
                        const SizedBox(width: 4),
                        Text('$streak дней', style: TextStyle(fontSize: 12, color: Colors.deepOrange)),
                      ],
                    ),
                ],
              ),
            ),
            AnimatedScale(
              scale: isCompleted ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              child: const Icon(Icons.check_circle_rounded, color: AppTheme.accentGreen, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}