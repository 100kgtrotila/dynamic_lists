import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/statistics_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/category_filter.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  List<Task> _tasks = [];
  TaskCategory? _selectedFilterCategory;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? tasksString = prefs.getString('tasks_data');

      if (tasksString != null) {
        setState(() {
          _tasks = (jsonDecode(tasksString) as List)
              .map((item) => Task.fromJson(item))
              .toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Помилка завантаження: $e')));
      }
    }
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'tasks_data',
        jsonEncode(_tasks.map((t) => t.toJson()).toList()),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Помилка збереження: $e')));
      }
    }
  }

  void _addTask(String title, TaskCategory category, Priority priority) {
    if (title.isEmpty) return;
    setState(() {
      _tasks.add(
        Task(
          id: DateTime.now().millisecondsSinceEpoch,
          title: title,
          category: category,
          priority: priority,
        ),
      );
    });
    _saveTasks();
  }

  void _toggleTask(int id) {
    setState(() {
      _tasks.firstWhere((t) => t.id == id).toggle();
    });
    _saveTasks();
  }

  void _deleteTask(int id) {
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
    });
    _saveTasks();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _selectedFilterCategory == null
        ? _tasks
        : _tasks
              .where((task) => task.category == _selectedFilterCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          StatisticsBar(tasks: _tasks),

          CategoryFilter(
            selectedCategory: _selectedFilterCategory,
            onCategoryChanged: (category) {
              setState(() => _selectedFilterCategory = category);
            },
          ),

          Expanded(
            child: filteredTasks.isEmpty
                ? const EmptyState()
                : ListView.builder(
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      return TaskTile(
                        task: task,
                        onToggle: () => _toggleTask(task.id),
                        onDelete: () => _deleteTask(task.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddTaskDialog(onAdd: _addTask),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
