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

  Color get priorityColor {
    switch (priority) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }

  IconData get categoryIcon {
    switch (category) {
      case TaskCategory.work:
        return Icons.work;
      case TaskCategory.personal:
        return Icons.person;
      case TaskCategory.shopping:
        return Icons.shopping_cart;
    }
  }

  void toggle() {
    isDone = !isDone;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
    'category': category.index,
    'priority': priority.index,
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      isDone: json['isDone'],
      category: TaskCategory.values[json['category'] ?? 1],
      priority: Priority.values[json['priority'] ?? 1],
    );
  }
}
