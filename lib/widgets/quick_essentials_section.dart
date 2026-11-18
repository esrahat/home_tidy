import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/task.dart';

/// Quick Essentials section widget
class QuickEssentialsSection extends StatelessWidget {
  final List<Task> essentialTasks;
  final Function(Task) onTaskTap;

  const QuickEssentialsSection({
    super.key,
    required this.essentialTasks,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    if (essentialTasks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingL,
            AppTheme.spacingXL,
            AppTheme.spacingL,
            AppTheme.spacingM,
          ),
          child: Row(
            children: [
              Icon(Icons.flash_on, color: AppTheme.accentColor),
              const SizedBox(width: AppTheme.spacingS),
              Text(
                'Quick Essentials',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        ...essentialTasks.map((task) => Card(
              margin: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingL,
                vertical: AppTheme.spacingXS,
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.getEnergyColor(task.energy).withOpacity(0.2),
                  child: Text(
                    '${task.minutes}',
                    style: TextStyle(
                      color: AppTheme.getEnergyColor(task.energy),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text(task.title),
                subtitle: Text('${task.frequency} • ${task.energy} energy'),
                trailing: IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 16),
                  onPressed: () => onTaskTap(task),
                ),
                onTap: () => onTaskTap(task),
              ),
            )),
      ],
    );
  }
}
