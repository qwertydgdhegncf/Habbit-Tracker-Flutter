import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const HabitTile({
    Key? key,
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(habit.id.toString()),
      onDismissed: (_) => onDelete(),
      background: Container(color: Colors.red),
      child: ListTile(
        title: Text(
          habit.title,
          style: TextStyle(
            decoration: habit.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: habit.isCompleted ? Colors.green : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: habit.isCompleted ? Colors.green : Colors.grey,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onToggle,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.check,
                size: 20,
                color: habit.isCompleted ? Colors.white : Colors.transparent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
