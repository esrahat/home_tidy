import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/zone.dart';
import '../models/task.dart';
import '../widgets/zone_status_card.dart';
import '../widgets/status_indicator.dart';

/// Home Status screen showing all zones
class HomeStatusScreen extends StatelessWidget {
  const HomeStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Status'),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final zones = provider.zones;
          final tasks = provider.tasks;
          final completions = provider.completions;
          
          // Sort by freshness (lowest first)
          final sortedZones = List<Zone>.from(zones)
            ..sort((a, b) => a.currentFreshness.compareTo(b.currentFreshness));

          // Get completed task IDs (completed recently within last 7 days)
          final completedTaskIds = completions
              .where((c) {
                final daysSince = DateTime.now().difference(c.completedAt).inDays;
                return daysSince <= 7; // Completed within last 7 days
              })
              .map((c) => c.taskId)
              .toSet();

          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            children: [
              // Summary card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overall Status',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatusSummary(
                            context,
                            'Fresh',
                            zones.where((z) => z.freshnessStatus == 'green').length,
                            AppTheme.statusGreen,
                          ),
                          _buildStatusSummary(
                            context,
                            'Needs Attention',
                            zones.where((z) => z.freshnessStatus == 'yellow').length,
                            AppTheme.statusYellow,
                          ),
                          _buildStatusSummary(
                            context,
                            'Urgent',
                            zones.where((z) => z.freshnessStatus == 'red').length,
                            AppTheme.statusRed,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              
              // Tasks Status Section
              Text(
                'All Tasks',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Green = Done • Yellow = Not Done',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              ...tasks.map((task) {
                final isCompleted = completedTaskIds.contains(task.id);
                final zone = zones.firstWhere(
                  (z) => z.id == task.zoneId,
                  orElse: () => zones.first,
                );
                return _buildTaskStatusCard(context, task, zone, isCompleted);
              }),
              const SizedBox(height: AppTheme.spacingXL),
              
              // Zones list
              Text(
                'All Zones',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingM),
              ...sortedZones.map((zone) => ZoneStatusCard(
                    zone: zone,
                    onTap: () {
                      // Could navigate to zone detail
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${zone.name} details (coming soon)')),
                      );
                    },
                  )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusSummary(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacingXS),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTaskStatusCard(
    BuildContext context,
    Task task,
    Zone zone,
    bool isCompleted,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: ListTile(
        leading: StatusIndicator(
          status: isCompleted ? 'green' : 'yellow',
          size: 16,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? AppTheme.textSecondary : null,
          ),
        ),
        subtitle: Text('${zone.name} • ${task.minutes} min • ${task.energy} energy'),
        trailing: isCompleted
            ? Icon(
                Icons.check_circle,
                color: AppTheme.successColor,
                size: 24,
              )
            : null,
      ),
    );
  }
}
