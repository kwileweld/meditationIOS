import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/repositories/habit_repository.dart';

class HabitListScreen extends ConsumerStatefulWidget {
  const HabitListScreen({super.key});

  @override
  ConsumerState<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends ConsumerState<HabitListScreen> {
  final Map<String, String> _iconLabels = {
    'water': 'Вода', 'book': 'Чтение', 'sport': 'Спорт', 'meditate': 'Медитация',
    'walk': 'Прогулка', 'sleep': 'Сон', 'food': 'Питание', 'pill': 'Таблетки', 'star': 'Другое',
  };

  IconData _getIconData(String name) {
    const icons = {
      'water': Icons.water_drop_rounded, 'book': Icons.menu_book_rounded,
      'sport': Icons.fitness_center_rounded, 'meditate': Icons.self_improvement_rounded,
      'walk': Icons.directions_walk_rounded, 'sleep': Icons.bedtime_rounded,
      'food': Icons.restaurant_rounded, 'pill': Icons.medication_rounded, 'star': Icons.star_rounded,
    };
    return icons[name] ?? Icons.star;
  }

void _deleteHabit(int habitId, String habitName) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Удалить привычку'),
      content: Text('Вы уверены, что хотите удалить "$habitName"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        TextButton(
          onPressed: () {
  ref.read(allHabitsProvider.notifier).deleteHabit(habitId);
  ref.read(dailyHabitsProvider.notifier).refresh();
  Navigator.pop(ctx);
},
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Удалить'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final allHabits = ref.watch(allHabitsProvider);
    final today = DateTime.now();
    final dailyNotifier = ref.read(dailyHabitsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Все привычки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-habit'),
          ),
        ],
      ),
      body: allHabits.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.list_alt_rounded, size: 64, color: AppTheme.primaryColor.withOpacity(0.4)),
                  const SizedBox(height: 16),
                  Text('Привычек пока нет', style: TextStyle(color: AppTheme.textSecondary, fontSize: 18)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.push('/add-habit'),
                    child: const Text('Добавить привычку'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: allHabits.length,
              itemBuilder: (context, index) {
                final habit = allHabits[index];
                final habitId = habit['id'] as int;
                final habitName = habit['name'] as String;
                final color = Color(int.parse((habit['colorHex'] as String).replaceFirst('#', '0xFF')));
                final isDone = dailyNotifier.isCompleted(habitId, today);
                final streak = dailyNotifier.getStreak(habitId);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      ref.read(allHabitsProvider.notifier).toggleHabit(habitId);
                      ref.read(dailyHabitsProvider.notifier).refresh();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDone ? AppTheme.accentGreen.withOpacity(0.1) : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDone ? AppTheme.accentGreen : AppTheme.primaryColor.withOpacity(0.1),
                          width: isDone ? 2 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (isDone ? AppTheme.accentGreen : color).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(_getIconData(habit['iconName'] as String),
                                  color: isDone ? AppTheme.accentGreen : color, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    habitName,
                                    style: TextStyle(
                                      decoration: isDone ? TextDecoration.lineThrough : null,
                                      color: isDone ? AppTheme.accentGreen : AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (streak > 0 || _iconLabels.containsKey(habit['iconName']))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        children: [
                                          Text(_iconLabels[habit['iconName']] ?? '',
                                              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                          if (streak > 0) ...[
                                            const SizedBox(width: 8),
                                            Icon(Icons.local_fire_department, size: 14, color: Colors.deepOrange),
                                            const SizedBox(width: 2),
                                            Text('$streak', style: TextStyle(fontSize: 12, color: Colors.deepOrange, fontWeight: FontWeight.w600)),
                                          ],
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _deleteHabit(habitId, habitName),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}