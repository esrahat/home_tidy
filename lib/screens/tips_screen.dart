import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

/// Tips screen showing curated cleaning tips
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tips'),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final tips = provider.tips;

          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(width: AppTheme.spacingS),
                          Text(
                            'Curated Tips',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingS),
                      Text(
                        'Tips are curated from professional housekeeping routines and time-tested home management methods.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              ...tips.map((tip) => Card(
                    child: ExpansionTile(
                      title: Text(tip.title),
                      subtitle: tip.duration != null
                          ? Text('${tip.duration} min')
                          : null,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(AppTheme.spacingM),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: tip.contentBullets.map((bullet) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppTheme.spacingS,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• '),
                                    Expanded(
                                      child: Text(
                                        bullet,
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
