import 'package:flutter/material.dart';
import '../models/task.dart';

class CategoryFilter extends StatelessWidget {
  final TaskCategory? selectedCategory;
  final Function(TaskCategory?) onCategoryChanged;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            selected: selectedCategory == null,
            onSelected: (_) => onCategoryChanged(null),
          ),
          const SizedBox(width: 8),
          ...TaskCategory.values.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Text(category.name.toUpperCase()),
                selected: selectedCategory == category,
                onSelected: (_) => onCategoryChanged(category),
              ),
            );
          }),
        ],
      ),
    );
  }
}
