import '../models/task.dart';
import '../models/zone.dart';
import '../models/user_preferences.dart';
import '../models/task_completion.dart';
import '../utils/time_window.dart';

/// Service for matching tasks to user's current context
class TaskMatcher {
  /// Find the best task for the user right now
  static Task? findBestTask({
    required List<Task> allTasks,
    required List<Zone> zones,
    required UserPreferences preferences,
    required List<TaskCompletion> recentCompletions,
    String? currentWindow,
  }) {
    // Filter tasks by mode (fresh vs hotel5)
    final modeTasks = allTasks.where((task) {
      // Map 'hotel' preference to 'hotel5' in tasks
      final taskMode = task.category;
      final userMode = preferences.mode == 'hotel' ? 'hotel5' : preferences.mode;
      return taskMode == userMode;
    }).toList();
    final window = currentWindow ?? TimeWindow.getCurrentWindow();
    final userEnergy = preferences.energyByWindow[window] ?? 'medium';

    // Filter tasks by availability
    final availableTasks = modeTasks.where((task) {
      // Check if task is in cooldown
      final lastCompletion = recentCompletions
          .where((c) => c.taskId == task.id)
          .fold<DateTime?>(
            null,
            (latest, completion) => latest == null ||
                    completion.completedAt.isAfter(latest)
                ? completion.completedAt
                : latest,
          );

      if (lastCompletion != null) {
        final hoursSince = DateTime.now().difference(lastCompletion).inHours;
        // Don't show tasks completed today - always exclude them from best task
        final daysSince = DateTime.now().difference(lastCompletion).inDays;
        if (daysSince == 0) {
          return false; // Task completed today - never show again today
        }
        // Also check cooldown for tasks completed in previous days
        if (hoursSince < task.cooldownHours) {
          return false; // Task still in cooldown
        }
      }

      // Check time window availability
      if (!preferences.selectedWindows.contains(window)) {
        return false;
      }

      // Check energy match
      if (task.energy != userEnergy) {
        return false;
      }

      // Check time preference
      if (task.minutes < preferences.preferredMinutesMin ||
          task.minutes > preferences.preferredMinutesMax) {
        return false;
      }

      return true;
    }).toList();

    if (availableTasks.isEmpty) {
      // Fallback: try any energy level in the same mode
      final fallbackTasks = modeTasks
          .where((task) =>
              task.minutes >= preferences.preferredMinutesMin &&
              task.minutes <= preferences.preferredMinutesMax)
          .toList();
      return fallbackTasks.isNotEmpty ? fallbackTasks.first : null;
    }

    // Score tasks based on urgency and priority
    final scoredTasks = availableTasks.map((task) {
      final zone = zones.firstWhere((z) => z.id == task.zoneId);
      double score = 0.0;

      // Priority zone bonus
      if (preferences.priorityZones.contains(zone.id)) {
        score += 30.0;
      }

      // Urgency bonus (lower freshness = higher urgency)
      final freshness = zone.currentFreshness;
      score += (100 - freshness) * 0.5;

      // Impact score
      score += task.impactScore * 0.3;

      // Priority bonus
      score += (4 - zone.priority) * 10.0;

      return MapEntry(task, score);
    }).toList();

    // Sort by score descending
    scoredTasks.sort((a, b) => b.value.compareTo(a.value));

    return scoredTasks.isNotEmpty ? scoredTasks.first.key : null;
  }

  /// Get alternative tasks (for swap feature)
  static List<Task> getAlternativeTasks({
    required List<Task> allTasks,
    required List<Zone> zones,
    required UserPreferences preferences,
    required List<TaskCompletion> recentCompletions,
    required Task currentTask,
    int limit = 3,
  }) {
    // Filter by mode (map 'hotel' to 'hotel5')
    final userMode = preferences.mode == 'hotel' ? 'hotel5' : preferences.mode;
    final modeTasks = allTasks.where((task) => task.category == userMode).toList();
    
    final alternatives = modeTasks
        .where((task) =>
            task.id != currentTask.id &&
            task.minutes >= preferences.preferredMinutesMin &&
            task.minutes <= preferences.preferredMinutesMax)
        .take(limit)
        .toList();

    return alternatives;
  }
}
