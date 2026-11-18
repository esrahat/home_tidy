import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

/// Profile screen with stats and settings
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final completions = provider.completions;
          final preferences = provider.preferences;

          // Calculate stats
          final totalTasks = completions.length;
          final thisWeekTasks = completions.where((c) {
            final weekAgo = DateTime.now().subtract(const Duration(days: 7));
            return c.completedAt.isAfter(weekAgo);
          }).length;

          // Calculate streak (simplified)
          int streak = 0;
          if (completions.isNotEmpty) {
            var currentDate = DateTime.now();
            for (final completion in completions.reversed) {
              final completionDate = DateTime(
                completion.completedAt.year,
                completion.completedAt.month,
                completion.completedAt.day,
              );
              final checkDate = DateTime(
                currentDate.year,
                currentDate.month,
                currentDate.day,
              );
              if (completionDate.isAtSameMomentAs(checkDate) ||
                  completionDate.isAtSameMomentAs(
                    checkDate.subtract(const Duration(days: 1)),
                  )) {
                streak++;
                currentDate = completionDate.subtract(const Duration(days: 1));
              } else {
                break;
              }
            }
          }

          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            children: [
              // Stats card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Stats',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(context, 'Total Tasks', totalTasks.toString()),
                          _buildStatItem(context, 'This Week', thisWeekTasks.toString()),
                          _buildStatItem(context, 'Day Streak', streak.toString()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),

              // Preferences
              if (preferences != null) ...[
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Notifications'),
                        subtitle: Text(
                          preferences.notificationsEnabled ? 'Enabled' : 'Disabled',
                        ),
                        trailing: Switch(
                          value: preferences.notificationsEnabled,
                          onChanged: (value) {
                            provider.savePreferences(
                              preferences.copyWith(notificationsEnabled: value),
                            );
                          },
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: const Text('Time Preferences'),
                        subtitle: Text(
                          '${preferences.preferredMinutesMin}-${preferences.preferredMinutesMax} min',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Edit preferences (coming soon)')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),
              ],

              // Task history
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Text(
                        'Recent Activity',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (completions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(AppTheme.spacingL),
                        child: Text('No tasks completed yet'),
                      )
                    else
                      ...completions.take(10).map((completion) {
                        final task = provider.tasks
                            .firstWhere((t) => t.id == completion.taskId);
                        return ListTile(
                          leading: const Icon(Icons.check_circle, color: AppTheme.successColor),
                          title: Text(task.title),
                          subtitle: Text(
                            '${completion.actualMinutes} min • ${_formatDate(completion.completedAt)}',
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppTheme.spacingXS),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
