import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/statistics_bar.dart';
import '../widgets/empty_state.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  List<Task> _tasks = [];
  TaskCategory? _selectedCategory;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('tasks');
    if (raw == null) {
      setState(() {
        _tasks = [
          Task(id: 1, title: 'Buy groceries', category: TaskCategory.shopping),
          Task(
            id: 2,
            title: 'Finish homework',
            isDone: true,
            category: TaskCategory.work,
          ),
          Task(
            id: 3,
            title: 'Call mom',
            category: TaskCategory.personal,
            priority: Priority.high,
          ),
        ];
      });
      return;
    }
    final List decoded = jsonDecode(raw);
    setState(() {
      _tasks = decoded
          .map(
            (e) => Task(
              id: e['id'],
              title: e['title'],
              isDone: e['isDone'],
              category: TaskCategory.values[e['category']],
              priority: Priority.values[e['priority']],
            ),
          )
          .toList();
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _tasks
          .map(
            (t) => {
              'id': t.id,
              'title': t.title,
              'isDone': t.isDone,
              'category': t.category.index,
              'priority': t.priority.index,
            },
          )
          .toList(),
    );
    await prefs.setString('tasks', encoded);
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
    _controller.clear();
    Navigator.of(context).pop();
  }

  void _toggleTask(int id) {
    setState(() {
      _tasks.firstWhere((t) => t.id == id).toggle();
    });
    _saveTasks();
  }

  void _deleteTask(int id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task deleted'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAddDialog() {
    TaskCategory selectedCategory = TaskCategory.personal;
    Priority selectedPriority = Priority.medium;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Task title',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                onSubmitted: (_) => _addTask(
                  _controller.text.trim(),
                  selectedCategory,
                  selectedPriority,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskCategory>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: TaskCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedCategory = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Priority>(
                initialValue: selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
                items: Priority.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Task(
                                  id: 0,
                                  title: '',
                                  priority: p,
                                ).priorityColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(p.name),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedPriority = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _controller.clear();
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => _addTask(
                _controller.text.trim(),
                selectedCategory,
                selectedPriority,
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _selectedCategory == null
        ? _tasks
        : _tasks.where((t) => t.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          StatisticsBar(tasks: _tasks),

          _buildCategoryFilter(),

          Expanded(
            child: filteredTasks.isEmpty
                ? const EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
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
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            selected: _selectedCategory == null,
            onSelected: (_) => setState(() => _selectedCategory = null),
          ),
          const SizedBox(width: 8),
          ...TaskCategory.values.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Row(
                  children: [
                    Icon(
                      Task(id: 0, title: '', category: c).categoryIcon,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(c.name),
                  ],
                ),
                selected: _selectedCategory == c,
                onSelected: (_) => setState(() => _selectedCategory = c),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
