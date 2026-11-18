import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/zone.dart';
import '../theme/app_theme.dart';
import 'energy_badge.dart';

/// Task card widget for displaying recommended tasks
class TaskCard extends StatelessWidget {
  final Task task;
  final Zone? zone;
  final String? explanation;
  final VoidCallback? onDone;
  final VoidCallback? onSwap;
  final VoidCallback? onStartTimer;
  final VoidCallback? onSnooze;

  const TaskCard({
    super.key,
    required this.task,
    this.zone,
    this.explanation,
    this.onDone,
    this.onSwap,
    this.onStartTimer,
    this.onSnooze,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Best Task Now',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                EnergyBadge(energy: task.energy),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),

            // Zone and time
            Row(
              children: [
                if (zone != null) ...[
                  Icon(
                    Icons.place,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: AppTheme.spacingXS),
                  Text(
                    zone!.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                ],
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: AppTheme.spacingXS),
                Text(
                  '${task.minutes} min',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),

            // Explanation
            if (explanation != null) ...[
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        explanation!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.primaryColor,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
            ],

            // Professional Notes (if available)
            if (task.proNotes.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 16,
                          color: AppTheme.accentColor,
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        Text(
                          'Pro Tip',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    ...task.proNotes.map((note) => Padding(
                          padding: const EdgeInsets.only(bottom: AppTheme.spacingXS),
                          child: Text(
                            '• $note',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
            ],

            // Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDone,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Done'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingS),
                IconButton(
                  onPressed: onSwap,
                  icon: const Icon(Icons.swap_horiz),
                  tooltip: 'Swap',
                ),
                IconButton(
                  onPressed: onStartTimer,
                  icon: const Icon(Icons.timer_outlined),
                  tooltip: 'Start Timer',
                ),
                IconButton(
                  onPressed: onSnooze,
                  icon: const Icon(Icons.snooze),
                  tooltip: 'Snooze',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
