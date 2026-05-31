import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PosesScreen extends StatelessWidget {
  const PosesScreen({super.key});

  static const List<Map<String, String>> _poses = [
    {
      'title': 'Лотос (Падмасана)',
      'description': 'Классическая поза для медитации. Сядьте на пол, скрестите ноги, положив каждую стопу на противоположное бедро. Спина прямая, руки на коленях, подбородок слегка опущен. Поза способствует концентрации, успокаивает ум и раскрывает тазобедренные суставы. Рекомендуется при достаточной гибкости.',
      'image': 'assets/poses/lotus.jpg',
    },
    {
      'title': 'Сейдза (сидя на пятках)',
      'description': 'Поза для тех, кому неудобно сидеть со скрещенными ногами. Встаньте на колени, опустите таз на пятки. Спина прямая, плечи расслаблены, руки на бёдрах. Поза улучшает осанку, снижает нагрузку на поясницу и подходит для длительной медитации. При необходимости положите подушку между тазом и пятками.',
      'image': 'assets/poses/seiza.jpg',
    },
    {
      'title': 'Лёжа (Шавасана)',
      'description': 'Поза полного расслабления. Лягте на спину, ноги на ширине плеч, руки вдоль тела ладонями вверх. Закройте глаза, дышите медленно и глубоко. Поза снимает напряжение со всего тела, идеальна для вечерней медитации и подготовки ко сну. Не рекомендуется при склонности к засыпанию во время медитации.',
      'image': 'assets/poses/lying.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Позы для медитации'),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: _poses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 24),
        itemBuilder: (context, index) {
          final pose = _poses[index];
          return Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Картинка
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.08),
                  ),
                  child: Image.asset(
                    pose['image']!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Если картинки нет — показываем иконку
                      return Center(
                        child: Icon(
                          Icons.self_improvement,
                          size: 64,
                          color: AppTheme.primaryColor.withOpacity(0.3),
                        ),
                      );
                    },
                  ),
                ),
                // Название и описание
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pose['title']!,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pose['description']!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}