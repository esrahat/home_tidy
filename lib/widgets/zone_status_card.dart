import 'package:flutter/material.dart';
import '../models/zone.dart';
import '../theme/app_theme.dart';
import 'status_indicator.dart';

/// Zone status card for Home Status screen
class ZoneStatusCard extends StatelessWidget {
  final Zone zone;
  final VoidCallback? onTap;

  const ZoneStatusCard({
    super.key,
    required this.zone,
    this.onTap,
  });

  String _getLastActivityText() {
    if (zone.lastCompletedAt == null) {
      return 'Never cleaned';
    }
    final daysSince = DateTime.now().difference(zone.lastCompletedAt!).inDays;
    if (daysSince == 0) return 'Today';
    if (daysSince == 1) return 'Yesterday';
    return '$daysSince days ago';
  }

  @override
  Widget build(BuildContext context) {
    final freshness = zone.currentFreshness;
    final status = zone.freshnessStatus;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Row(
            children: [
              StatusIndicator(status: status, size: 16),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      _getLastActivityText(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${freshness.toInt()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    LinearProgressIndicator(
                      value: freshness / 100,
                      backgroundColor: AppTheme.textSecondary.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getStatusColor(status),
                      ),
                      minHeight: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'green':
        return AppTheme.statusGreen;
      case 'yellow':
        return AppTheme.statusYellow;
      case 'red':
        return AppTheme.statusRed;
      default:
        return AppTheme.textSecondary;
    }
  }
}
