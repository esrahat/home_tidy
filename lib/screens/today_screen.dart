import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../services/task_matcher.dart';
import '../utils/time_window.dart';
import '../widgets/task_card.dart';
import '../widgets/quick_mode_card.dart';
import '../widgets/quick_essentials_section.dart';
import '../widgets/fast_tools_section.dart';

/// Today screen showing the best task recommendation
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<String>? _quickEssentialIds;
  Map<String, dynamic>? _fastToolsAndTips;

  @override
  void initState() {
    super.initState();
    _loadQuickEssentials();
    _loadFastToolsAndTips();
  }

  Future<void> _loadQuickEssentials() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final essentials = await provider.getQuickEssentials();
    if (mounted) {
      setState(() => _quickEssentialIds = essentials);
    }
  }

  Future<void> _loadFastToolsAndTips() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final data = await provider.getFastToolsAndTips();
    if (mounted) {
      setState(() => _fastToolsAndTips = data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<AppProvider>(context, listen: false).refreshBestTask();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final bestTask = provider.currentBestTask;
          final zones = provider.zones;
          final preferences = provider.preferences;

          if (preferences == null) {
            return const Center(child: Text('Please complete onboarding'));
          }

          final currentWindow = TimeWindow.getCurrentWindow();

          final progress = provider.getProgressForMode(preferences.mode);
          final modeLabel = preferences.mode == 'hotel' ? '5 Star Hotel' : 'Fresh';
          
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mode Selector and Progress Indicator
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mode Selector
                      Row(
                        children: [
                          Expanded(
                            child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'fresh',
                                  label: Text('Fresh'),
                                  icon: Icon(Icons.local_florist),
                                ),
                                ButtonSegment(
                                  value: 'hotel',
                                  label: Text('5 Star Hotel'),
                                  icon: Icon(Icons.star),
                                ),
                              ],
                              selected: {preferences.mode},
                              onSelectionChanged: (Set<String> newSelection) async {
                                final newMode = newSelection.first;
                                provider.savePreferences(
                                  preferences.copyWith(mode: newMode),
                                );
                                // Reload essentials for new mode
                                await _loadQuickEssentials();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      
                      // Progress Indicator
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spacingL),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$modeLabel Progress',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${progress.toInt()}%',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: _getProgressColor(progress),
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacingM),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: progress / 100,
                                  minHeight: 12,
                                  backgroundColor: AppTheme.textSecondary.withOpacity(0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _getProgressColor(progress),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppTheme.spacingS),
                              Text(
                                _getProgressMessage(progress, preferences.mode),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spacingL,
                    0,
                    AppTheme.spacingL,
                    AppTheme.spacingL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good ${_getTimeGreeting()}!',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        'Here\'s your best task for ${TimeWindow.getDisplayName(currentWindow)}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),

                // Best task card
                if (bestTask != null) ...[
                  TaskCard(
                    task: bestTask,
                    zone: zones.firstWhere((z) => z.id == bestTask.zoneId),
                    explanation: _getTaskExplanation(bestTask, zones, preferences),
                    onDone: () => _handleDone(context, provider, bestTask),
                    onSwap: () => _handleSwap(context, provider, bestTask),
                    onStartTimer: () => _handleStartTimer(context, bestTask),
                    onSnooze: () => _handleSnooze(context, provider),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingXL),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 64,
                              color: AppTheme.successColor,
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            Text(
                              'All caught up!',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            Text(
                              'No tasks available right now. Check back later!',
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                // Quick modes section
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spacingL,
                    AppTheme.spacingXL,
                    AppTheme.spacingL,
                    AppTheme.spacingM,
                  ),
                  child: Text(
                    'Quick Modes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                QuickModeCard(
                  title: '2-Minute Rescue',
                  subtitle: 'Quick surface wipe and tidy',
                  minutes: 2,
                  icon: Icons.flash_on,
                  onTap: () => _handleQuickMode(context, 2),
                ),
                QuickModeCard(
                  title: '10-Minute Refresh',
                  subtitle: 'Quick clean of a small zone',
                  minutes: 10,
                  icon: Icons.refresh,
                  onTap: () => _handleQuickMode(context, 10),
                ),
                QuickModeCard(
                  title: 'Company Coming',
                  subtitle: '20-minute focused clean',
                  minutes: 20,
                  icon: Icons.people,
                  onTap: () => _handleQuickMode(context, 20),
                ),

                // Quick Essentials Section/
                if (_quickEssentialIds != null) ...[
                  Builder(
                    builder: (context) {
                      // Get tasks by IDs
                      final essentialTasks = _quickEssentialIds!
                          .map((id) {
                            // Extract task ID from string like "Entryway reset (F01)"
                            final match = RegExp(r'\(([^)]+)\)').firstMatch(id);
                            final taskId = match?.group(1) ?? id;
                            return provider.tasks.firstWhere(
                              (t) => t.id == taskId,
                              orElse: () => provider.tasks.first,
                            );
                          })
                          .where((task) =>
                              TaskMatcher.normalizeMode(task.category) ==
                              TaskMatcher.normalizeMode(preferences.mode))
                          .toList();
                      
                      return QuickEssentialsSection(
                        essentialTasks: essentialTasks,
                        onTaskTap: (task) => _handleTaskTap(context, provider, task),
                      );
                    },
                  ),
                ],

                // Fast Tools and Tips Section
                if (_fastToolsAndTips != null) ...[
                  FastToolsSection(
                    fastTools: (_fastToolsAndTips!['fastTools'] as List?)
                            ?.cast<Map<String, dynamic>>() ?? [],
                    quickProTips: (_fastToolsAndTips!['quickProTips'] as List?)
                            ?.cast<Map<String, dynamic>>() ?? [],
                  ),
                ],

                const SizedBox(height: AppTheme.spacingL),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleTaskTap(BuildContext context, AppProvider provider, task) {
    // Show task details with professional notes and tools
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (innerContext, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Row(
                children: [
                  Chip(label: Text('${task.minutes} min')),
                  const SizedBox(width: AppTheme.spacingS),
                  Chip(label: Text(task.energy)),
                  const SizedBox(width: AppTheme.spacingS),
                  Chip(label: Text(task.frequency)),
                ],
              ),
              const SizedBox(height: AppTheme.spacingL),
              if (task.steps.isNotEmpty) ...[
                Text(
                  'Steps',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTheme.spacingS),
                ...task.steps.map((step) => Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• '),
                          Expanded(child: Text(step)),
                        ],
                      ),
                    )),
                const SizedBox(height: AppTheme.spacingL),
              ],
              if (task.toolIds.isNotEmpty) ...[
                Text(
                  'Recommended Tools',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTheme.spacingS),
                ...task.toolIds.map((toolId) {
                  final tool = provider.getTool(toolId);
                  if (tool == null) return const SizedBox.shrink();
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
                    child: ListTile(
                      leading: const Icon(Icons.build),
                      title: Text(tool.name),
                      subtitle: Text(tool.why),
                    ),
                  );
                }),
                const SizedBox(height: AppTheme.spacingL),
              ],
              if (task.proNotes.isNotEmpty) ...[
                Text(
                  'Professional Notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTheme.spacingS),
                ...task.proNotes.map((note) => Card(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.lightbulb, color: AppTheme.primaryColor, size: 20),
                            const SizedBox(width: AppTheme.spacingS),
                            Expanded(child: Text(note)),
                          ],
                        ),
                      ),
                    )),
              ],
              const SizedBox(height: AppTheme.spacingL),
              ElevatedButton.icon(
                onPressed: () async {
                  await provider.completeTask(task, task.minutes);
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ ${task.title} completed!'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Mark as Done'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  String _getTaskExplanation(task, zones, preferences) {
    final zone = zones.firstWhere((z) => z.id == task.zoneId);
    final freshness = zone.currentFreshness;
    
    if (preferences.priorityZones.contains(zone.id)) {
      return 'This is one of your priority zones and needs attention.';
    } else if (freshness < 40) {
      return 'This zone needs attention to stay fresh.';
    } else {
      return 'Perfect timing for this quick task!';
    }
  }

  void _handleDone(BuildContext context, AppProvider provider, task) async {
    // Mark as complete with estimated time
    await provider.completeTask(task, task.minutes);
    
    // Show success message (context is safe as we're in a widget method)
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ${task.title} completed!'),
        backgroundColor: AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ));
    }
    
    // The task will automatically disappear as the provider updates currentBestTask
  }

  void _handleSwap(BuildContext context, AppProvider provider, currentTask) {
    final alternatives = provider.getAlternativeTasks(currentTask);
    
    if (alternatives.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No alternative tasks available')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => ListView.builder(
        itemCount: alternatives.length,
        itemBuilder: (context, index) {
          final task = alternatives[index];
          return ListTile(
            title: Text(task.title),
            subtitle: Text('${task.minutes} min • ${task.energy} energy'),
            onTap: () {
              Navigator.pop(sheetContext);
              // Update best task (simplified - in real app would update provider)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switched to ${task.title}')),
              );
            },
          );
        },
      ),
    );
  }

  void _handleStartTimer(BuildContext context, task) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start Timer'),
        content: Text('Timer for ${task.minutes} minutes'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Timer started (feature coming soon)')),
              );
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _handleSnooze(BuildContext context, AppProvider provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task snoozed for 1 hour')),
    );
    // In real app, would update task availability
  }

  Color _getProgressColor(double progress) {
    if (progress >= 80) return AppTheme.statusGreen;
    if (progress >= 50) return AppTheme.statusYellow;
    return AppTheme.statusRed;
  }

  String _getProgressMessage(double progress, String mode) {
    if (mode == 'hotel') {
      if (progress >= 80) return '🏨 Your home is 5-star hotel ready!';
      if (progress >= 50) return '✨ Getting there! Keep up the hotel-level maintenance.';
      return '🛏️ Start working towards that 5-star hotel feel.';
    } else {
      if (progress >= 80) return '🌿 Your home is fresh and tidy!';
      if (progress >= 50) return '💚 Good progress! Keep maintaining freshness.';
      return '🍃 Let\'s get your home feeling fresh.';
    }
  }

  void _handleQuickMode(BuildContext context, int minutes) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final allTasks = provider.tasks;
    final zones = provider.zones;
    final preferences = provider.preferences;
    
    if (preferences == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete onboarding first')),
      );
      return;
    }
    
    // Filter tasks by duration (exact match or within range)
    final quickTasks = allTasks.where((task) {
      // For 2 minutes: show tasks that are 2-3 minutes
      // For 10 minutes: show tasks that are 10-15 minutes
      // For 20 minutes: show tasks that are 15-25 minutes
      if (minutes == 2) {
        return task.minutes >= 2 && task.minutes <= 3;
      } else if (minutes == 10) {
        return task.minutes >= 10 && task.minutes <= 15;
      } else if (minutes == 20) {
        return task.minutes >= 15 && task.minutes <= 25;
      }
      return false;
    }).toList();
    
    if (quickTasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No tasks available for $minutes-minute quick mode')),
      );
      return;
    }
    
    // Show modal with task options
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (innerContext, scrollController) => Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Column(
                  children: [
                    Text(
                      '$minutes-Minute Mode',
                      style: Theme.of(innerContext).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      '${quickTasks.length} task${quickTasks.length == 1 ? '' : 's'} available',
                      style: Theme.of(innerContext).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // Task list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  itemCount: quickTasks.length,
                  itemBuilder: (listContext, index) {
                    final task = quickTasks[index];
                    final zone = zones.firstWhere(
                      (z) => z.id == task.zoneId,
                      orElse: () => zones.first,
                    );
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.getEnergyColor(task.energy).withOpacity(0.2),
                          child: Text(
                            '${task.minutes}',
                            style: TextStyle(
                              color: AppTheme.getEnergyColor(task.energy),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(task.title),
                        subtitle: Text('${zone.name} • ${task.energy} energy'),
                        trailing: IconButton(
                          icon: const Icon(Icons.check_circle_outline),
                          color: AppTheme.successColor,
                          onPressed: () async {
                            await provider.completeTask(task, task.minutes);
                            if (!sheetContext.mounted) return;
                            Navigator.pop(sheetContext);
                            // Use outer context which is safe
                            final outerContext = context;
                            if (!outerContext.mounted) return;
                            ScaffoldMessenger.of(outerContext).showSnackBar(
                              SnackBar(
                                content: Text('✅ ${task.title} completed!'),
                                backgroundColor: AppTheme.successColor,
                              ),
                            );
                          },
                        ),
                        onTap: () async {
                          await provider.completeTask(task, task.minutes);
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                          // Use outer context which is safe
                          final outerContext = context;
                          if (!outerContext.mounted) return;
                          ScaffoldMessenger.of(outerContext).showSnackBar(
                            SnackBar(
                              content: Text('✅ ${task.title} completed!'),
                              backgroundColor: AppTheme.successColor,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
