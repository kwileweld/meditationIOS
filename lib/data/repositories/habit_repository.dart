import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HabitRepository {
  final List<Map<String, dynamic>> _habits = [];
  final Map<int, Set<DateTime>> _completions = {};

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();

    final habitsJson = prefs.getString('habits');
    if (habitsJson != null) {
      final List<dynamic> decoded = json.decode(habitsJson);
      _habits.clear();
      for (final h in decoded) {
        _habits.add(Map<String, dynamic>.from(h));
      }
    }

    final completionsJson = prefs.getString('completions');
    if (completionsJson != null) {
      final Map<String, dynamic> decoded = json.decode(completionsJson);
      _completions.clear();
      for (final entry in decoded.entries) {
        final habitId = int.parse(entry.key);
        final dates = (entry.value as List<dynamic>)
            .map((d) => DateTime.parse(d as String))
            .toSet();
        _completions[habitId] = dates;
      }
    }
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('habits', json.encode(_habits));

    final completionsMap = <String, List<String>>{};
    for (final entry in _completions.entries) {
      completionsMap[entry.key.toString()] =
          entry.value.map((d) => d.toIso8601String().split('T')[0]).toList();
    }
    await prefs.setString('completions', json.encode(completionsMap));
  }

  void addHabit({
    required String name,
    required String iconName,
    required String colorHex,
    required List<int> daysOfWeek,
    bool reminderEnabled = false,
    int reminderHour = 9,
    int reminderMinute = 0,
  }) {
    final id = _habits.isEmpty ? 1 : (_habits.map((h) => h['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    _habits.add({
      'id': id,
      'name': name,
      'iconName': iconName,
      'colorHex': colorHex,
      'daysOfWeek': daysOfWeek,
      'reminderEnabled': reminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    });
    _completions[id] = {};
    _saveToStorage();
  }

  void deleteHabit(int habitId) {
    _habits.removeWhere((h) => h['id'] == habitId);
    _completions.remove(habitId);
    _saveToStorage();
  }

  void markComplete(int habitId, DateTime date) {
    _completions[habitId] ??= {};
    _completions[habitId]!.add(DateTime(date.year, date.month, date.day));
    _saveToStorage();
  }

  void unmarkComplete(int habitId, DateTime date) {
    _completions[habitId]?.remove(DateTime(date.year, date.month, date.day));
    _saveToStorage();
  }

  bool isCompleted(int habitId, DateTime date) {
    return _completions[habitId]?.contains(DateTime(date.year, date.month, date.day)) ?? false;
  }

  int getStreak(int habitId) {
    final completions = _completions[habitId] ?? {};
    if (completions.isEmpty) return 0;
    int streak = 0;
    var currentDate = DateTime.now();
    while (completions.contains(DateTime(currentDate.year, currentDate.month, currentDate.day))) {
      streak++;
      currentDate = currentDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<Map<String, dynamic>> getHabitsForDay(DateTime date) {
    final dayOfWeek = date.weekday;
    return _habits.where((h) {
      final daysRaw = h['daysOfWeek'];
      final List<int> days;
      if (daysRaw is List<int>) {
        days = daysRaw;
      } else if (daysRaw is List<dynamic>) {
        days = daysRaw.map((d) => d is int ? d : int.parse(d.toString())).toList();
      } else {
        return false;
      }
      return days.contains(dayOfWeek);
    }).toList();
  }

  List<Map<String, dynamic>> getAllHabits() => List.unmodifiable(_habits);
}

// Один общий Notifier для всего
class HabitNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  final HabitRepository _repo;
  bool _isDailyMode;

  HabitNotifier(this._repo, {bool dailyMode = true})
      : _isDailyMode = dailyMode,
        super([]) {
    _init();
  }

  Future<void> _init() async {
    await _repo.loadFromStorage();
    refresh();
  }

  void refresh() {
    if (_isDailyMode) {
      state = _repo.getHabitsForDay(DateTime.now());
    } else {
      state = _repo.getAllHabits();
    }
  }

  void addHabit({
    required String name,
    required String iconName,
    required String colorHex,
    required List<int> daysOfWeek,
    bool reminderEnabled = false,
    int reminderHour = 9,
    int reminderMinute = 0,
  }) {
    _repo.addHabit(
      name: name,
      iconName: iconName,
      colorHex: colorHex,
      daysOfWeek: daysOfWeek,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );
    refresh();
  }

  void deleteHabit(int habitId) {
    _repo.deleteHabit(habitId);
    refresh();
  }

  void toggleHabit(int habitId) {
    final today = DateTime.now();
    if (_repo.isCompleted(habitId, today)) {
      _repo.unmarkComplete(habitId, today);
    } else {
      _repo.markComplete(habitId, today);
    }
    refresh();
  }

  bool isCompleted(int habitId, DateTime date) => _repo.isCompleted(habitId, date);
  int getStreak(int habitId) => _repo.getStreak(habitId);
}

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository();
});

final dailyHabitsProvider = StateNotifierProvider<HabitNotifier, List<Map<String, dynamic>>>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return HabitNotifier(repo, dailyMode: true);
});

final allHabitsProvider = StateNotifierProvider<HabitNotifier, List<Map<String, dynamic>>>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return HabitNotifier(repo, dailyMode: false);
});