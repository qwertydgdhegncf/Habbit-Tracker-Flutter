import 'package:flutter/material.dart';
import '../providers/habit_provider.dart';
import '../../widgets/habit_tile.dart';
import 'package:provider/provider.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({Key? key}) : super(key: key);

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  @override
  void initState() {
    super.initState();
    // Load habits on start
    Provider.of<HabitProvider>(context, listen: false).loadHabits();
  }

  void _showAddDialog() {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Habit'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Habit Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty) {
                await Provider.of<HabitProvider>(context, listen: false)
                    .addHabit(titleController.text);
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Habits')),
      body: Consumer<HabitProvider>(
        builder: (ctx, habitProvider, child) {
          if (habitProvider.habits.isEmpty) {
            return const Center(child: Text('Start building good habits!'));
          }
          return ListView.builder(
            itemCount: habitProvider.habits.length,
            itemBuilder: (ctx, index) {
              final habit = habitProvider.habits[index];
              return HabitTile(
                habit: habit,
                onToggle: () => habitProvider.toggleHabit(habit),
                onDelete: () => habitProvider.deleteHabit(habit.id!),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
