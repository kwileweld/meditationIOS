import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _habitReminder = true;
  bool _meditationReminder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Text('Настройки', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 24),
            Text('Уведомления', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Напоминание о привычках'),
                    subtitle: Text('Ежедневно в 09:00', style: TextStyle(color: Colors.grey[500])),
                    value: _habitReminder,
                    onChanged: (v) => setState(() => _habitReminder = v),
                    activeColor: AppTheme.primaryColor,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    title: const Text('Напоминание о медитации'),
                    subtitle: Text('Ежедневно в 20:00', style: TextStyle(color: Colors.grey[500])),
                    value: _meditationReminder,
                    onChanged: (v) => setState(() => _meditationReminder = v),
                    activeColor: AppTheme.primaryColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('О приложении', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(16)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mindful Habits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Версия 1.0.0', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Приложение для медитаций и отслеживания привычек. Дипломный проект.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}