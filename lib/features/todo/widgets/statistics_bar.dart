import 'package:flutter/material.dart';
import '../models/task.dart';

class StatisticsBar extends StatelessWidget {
  final List<Task> tasks;

  const StatisticsBar({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.isDone).length;
    final total = tasks.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(
        context,
      ).colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed of $total completed',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Icon(
                Icons.check_circle,
                color: completed == total && total > 0
                    ? Colors.green
                    : Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.grey[200],
            ),
          ),
        ],
      ),
    );
  }
}
