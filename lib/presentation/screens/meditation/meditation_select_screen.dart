import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'poses_screen.dart';

class MeditationSelectScreen extends StatefulWidget {
  const MeditationSelectScreen({super.key});

  @override
  State<MeditationSelectScreen> createState() => _MeditationSelectScreenState();
}

class _MeditationSelectScreenState extends State<MeditationSelectScreen> {
  int _selectedDuration = 5;
  String _selectedBgSound = 'none';

  final _durations = [3, 5, 10, 15, 20];

  final _bgSounds = [
    {'id': 'none', 'icon': Icons.volume_off_rounded, 'label': 'Тишина'},
    {'id': 'rain', 'icon': Icons.water_drop_rounded, 'label': 'Дождь'},
    {'id': 'forest', 'icon': Icons.forest_rounded, 'label': 'Лес'},
    {'id': 'ocean', 'icon': Icons.waves_rounded, 'label': 'Океан'},
  ];

  void _startMeditation() {
    context.push(
      '/meditate/play?duration=$_selectedDuration&sound=$_selectedBgSound',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Заголовок и кнопка поз
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Медитация', style: Theme.of(context).textTheme.headlineLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Осознанное дыхание',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PosesScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.15),
                        ),
                      ),
                      child: const Icon(
                        Icons.accessibility_new_rounded,
                        size: 22,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Описание
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.self_improvement, color: AppTheme.primaryDark, size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Следуйте за кругом:\nвдох — круг расширяется,\nвыдох — круг сужается.',
                        style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Длительность
              Text('Длительность', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Выберите продолжительность медитации',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _durations.map((dur) {
                  final isSelected = _selectedDuration == dur;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDuration = dur),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryColor : AppTheme.primaryColor.withOpacity(0.1),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dur',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'мин',
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? Colors.white70 : AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // Фоновый звук
              Text('Фоновый звук', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Добавьте звуки природы для глубокого расслабления',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _bgSounds.map((sound) {
                  final isSelected = _selectedBgSound == sound['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedBgSound = sound['id'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.15)
                            : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryColor : AppTheme.primaryColor.withOpacity(0.1),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            sound['icon'] as IconData,
                            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            sound['label'] as String,
                            style: TextStyle(
                              color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 40),

              // Кнопка Начать
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startMeditation,
                  child: const Text('Начать медитацию'),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}