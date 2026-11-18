import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Routine screen showing weekly anchor tasks
class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Auto-generate routine (coming soon)')),
              );
            },
            tooltip: 'Auto-generate',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Anchor Tasks',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  Text(
                    'One focused task per day to keep your home fresh',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          ...days.map((day) => Card(
                child: ListTile(
                  title: Text(day),
                  subtitle: const Text('Tap to set anchor task'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Edit $day routine (coming soon)')),
                    );
                  },
                ),
              )),
          const SizedBox(height: AppTheme.spacingM),
          Card(
            color: AppTheme.warningColor.withOpacity(0.1),
            child: ListTile(
              leading: Icon(Icons.event_busy, color: AppTheme.warningColor),
              title: const Text('No-Clean Days'),
              subtitle: const Text('Set days when you skip cleaning'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No-clean days (coming soon)')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
