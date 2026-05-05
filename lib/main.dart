import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/todo/screens/todo_screen.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Tasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const TodoScreen(),
    );
  }
}
