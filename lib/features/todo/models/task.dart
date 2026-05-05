import 'package:flutter/material.dart';

enum TaskCategory { work, personal, shopping }

enum Priority { low, medium, high }

class Task {
  final int id;
  final String title;
  bool isDone;
  final TaskCategory category;
  final Priority priority;

  Task({
    required this.id,
    required this.title,
    this.isDone = false,
    this.category = TaskCategory.personal,
    this.priority = Priority.medium,
  });
  void toggle() {
    isDone = !isDone;
  }

  Color get priorityColor => switch (priority) {
    Priority.low => Colors.green,
    Priority.medium => Colors.orange,
    Priority.high => Colors.red,
  };

  IconData get categoryIcon => switch (category) {
    TaskCategory.work => Icons.work,
    TaskCategory.personal => Icons.person,
    TaskCategory.shopping => Icons.shopping_cart,
  };
}
