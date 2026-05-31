import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/repositories/habit_repository.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _nameController = TextEditingController();
  String _selectedIcon = 'star';
  String _selectedColor = '#7C83FD';
  final List<int> _selectedDays = [1, 2, 3, 4, 5, 6, 7];

  static const _icons = ['water', 'book', 'sport', 'meditate', 'walk', 'sleep', 'food', 'pill', 'star'];
  static const _iconLabels = {
    'water': 'Вода', 'book': 'Чтение', 'sport': 'Спорт', 'meditate': 'Медитация',
    'walk': 'Прогулка', 'sleep': 'Сон', 'food': 'Питание', 'pill': 'Таблетки', 'star': 'Другое',
  };
  static const _colors = ['#7C83FD', '#96BAFF', '#6FCF97', '#F2C94C', '#F2994A', '#EB5757', '#BB6BD9'];
  static const _dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  IconData _getIconData(String name) {
    const icons = {
      'water': Icons.water_drop_rounded, 'book': Icons.menu_book_rounded,
      'sport': Icons.fitness_center_rounded, 'meditate': Icons.self_improvement_rounded,
      'walk': Icons.directions_walk_rounded, 'sleep': Icons.bedtime_rounded,
      'food': Icons.restaurant_rounded, 'pill': Icons.medication_rounded, 'star': Icons.star_rounded,
    };
    return icons[name] ?? Icons.star;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
  if (_nameController.text.trim().isEmpty) return;

  ref.read(dailyHabitsProvider.notifier).addHabit(
        name: _nameController.text.trim(),
        iconName: _selectedIcon,
        colorHex: _selectedColor,
        daysOfWeek: _selectedDays,
      );

  // Обновляем список всех привычек
  ref.read(allHabitsProvider.notifier).refresh();

  context.pop();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новая привычка'),
        actions: [TextButton(onPressed: _save, child: const Text('Сохранить', style: TextStyle(fontWeight: FontWeight.bold)))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Название', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Например: Выпить воды',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            Text('Иконка', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: _icons.map((icon) {
                final isSelected = _selectedIcon == icon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.2) : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.transparent, width: 2),
                    ),
                    child: Column(
                      children: [
                        Icon(_getIconData(icon), color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
                        const SizedBox(height: 4),
                        Text(_iconLabels[icon]!, style: TextStyle(fontSize: 11, color: isSelected ? Theme.of(context).primaryColor : Colors.grey)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Цвет', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: _colors.map((hex) {
                final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
                final isSelected = _selectedColor == hex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle,
                      border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                      boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)] : null,
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Дни недели', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(7, (index) {
                final day = index + 1;
                final isSelected = _selectedDays.contains(day);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) { _selectedDays.remove(day); } else { _selectedDays.add(day); _selectedDays.sort(); }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(_dayNames[index], style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : Colors.grey,
                      )),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _save, child: const Text('Добавить привычку'))),
          ],
        ),
      ),
    );
  }
}