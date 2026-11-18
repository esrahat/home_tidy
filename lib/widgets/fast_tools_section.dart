import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Fast Tools and Quick Pro Tips section
class FastToolsSection extends StatelessWidget {
  final List<Map<String, dynamic>> fastTools;
  final List<Map<String, dynamic>> quickProTips;

  const FastToolsSection({
    super.key,
    required this.fastTools,
    required this.quickProTips,
  });

  @override
  Widget build(BuildContext context) {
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
              Icon(Icons.build, color: AppTheme.primaryColor),
              const SizedBox(width: AppTheme.spacingS),
              Text(
                'Fast Tools + Quick Pro Tips',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        
        // Fast Tools
        if (fastTools.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
            child: Text(
              'Fast Tools',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          ...fastTools.map((tool) => Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingL,
                  vertical: AppTheme.spacingXS,
                ),
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline, color: AppTheme.primaryColor),
                  title: Text(tool['tool'] as String),
                  subtitle: Text(
                    tool['why'] as String,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              )),
        ],

        const SizedBox(height: AppTheme.spacingM),

        // Quick Pro Tips
        if (quickProTips.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
            child: Text(
              'Quick Pro Tips',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          ...quickProTips.map((tip) => Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingL,
                  vertical: AppTheme.spacingXS,
                ),
                child: ExpansionTile(
                  leading: Icon(Icons.lightbulb_outline, color: AppTheme.accentColor),
                  title: Text(tip['tip'] as String),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Text(
                        tip['detail'] as String,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ],
    );
  }
}
