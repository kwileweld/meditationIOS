import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../widgets/habit_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final List<String> _quotes = [
    'Каждый день — это новый шанс изменить свою жизнь.',
    'Маленькие шаги ведут к большим переменам.',
    'Дисциплина — это мост между целями и достижениями.',
    'Спокойствие ума — величайшее богатство.',
    'То, что мы делаем сегодня, определяет наше завтра.',
  ];
  String _quote = 'Каждый день — это новый шанс изменить свою жизнь.';

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Доброе утро';
    if (hour >= 12 && hour < 17) return 'Добрый день';
    return 'Добрый вечер';
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final habits = ref.watch(dailyHabitsProvider);
    final profile = ref.watch(profileProvider);
    final dateStr = DateFormat('d MMMM, EEEE', 'ru').format(today);
    final greeting = _getGreeting();
    final displayName = profile.name.isNotEmpty ? ', ${profile.name}' : '';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$greeting$displayName!', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 6),
                    Text(dateStr[0].toUpperCase() + dateStr.substring(1),
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: GestureDetector(
                  onTap: () => context.go('/meditate'),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7EC8A0), Color(0xFF5BA87A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7EC8A0).withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Медитация', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
                              const SizedBox(height: 4),
                              Text('Начни с 5 минут осознанности',
                                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow_rounded, size: 36, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GestureDetector(
                  onTap: () => setState(() => _quote = (_quotes..shuffle()).first),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.15)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.format_quote_rounded, color: AppTheme.primaryColor, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(_quote,
                              style: const TextStyle(fontStyle: FontStyle.italic, color: AppTheme.textSecondary, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Привычки на сегодня', style: Theme.of(context).textTheme.headlineMedium),
                    TextButton(
                      onPressed: () => context.go('/habits'),
                      child: const Text('Все', style: TextStyle(color: AppTheme.primaryDark)),
                    ),
                  ],
                ),
              ),
            ),
            if (habits.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.nightlight_round, size: 64, color: AppTheme.primaryColor.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      Text('Привычек пока нет.\nДобавьте первую!',
                          textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.push('/add-habit'),
                        child: const Text('Добавить привычку'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final habit = habits[index];
                    final habitId = habit['id'] as int;
                    final notifier = ref.read(dailyHabitsProvider.notifier);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      child: HabitCard(
                        id: habitId,
                        name: habit['name'] as String,
                        iconName: habit['iconName'] as String,
                        colorHex: habit['colorHex'] as String,
                        isCompleted: notifier.isCompleted(habitId, today),
                        streak: notifier.getStreak(habitId),
                        onToggle: () => notifier.toggleHabit(habitId),
                      ),
                    );
                  },
                  childCount: habits.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}