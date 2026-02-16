import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../database_helper.dart';

class HabitProvider with ChangeNotifier {
  List<Habit> _habits = [];

  List<Habit> get habits => _habits;

  Future<void> loadHabits() async {
    _habits = await DatabaseHelper.instance.readAllHabits();
    notifyListeners();
  }

  Future<void> addHabit(String title) async {
    final habit = Habit(title: title);
    final newHabit = await DatabaseHelper.instance.create(habit);
    _habits.add(newHabit);
    notifyListeners();
  }

  Future<void> toggleHabit(Habit habit) async {
    final updatedHabit = habit.copyWith(isCompleted: !habit.isCompleted);
    await DatabaseHelper.instance.update(updatedHabit);
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = updatedHabit;
      notifyListeners();
    }
  }

  Future<void> deleteHabit(int id) async {
    await DatabaseHelper.instance.delete(id);
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
