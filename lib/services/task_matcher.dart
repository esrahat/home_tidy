import '../models/task.dart';
import '../models/zone.dart';
import '../models/user_preferences.dart';
import '../models/task_completion.dart';
import '../utils/time_window.dart';

/// Service for matching tasks to user's current context
class TaskMatcher {
  /// Canonical name for a cleaning mode.
  ///
  /// The task catalogue is seeded from two sources that spell the premium mode
  /// differently: `assets/data/tasks.json` uses `hotel5`, while the hardcoded
  /// [SeedData] fallback uses `hotel`. User preferences store `hotel`.
  /// Normalising both sides means hotel mode matches whichever catalogue the
  /// device happens to have been seeded from.
  static String normalizeMode(String mode) =>
      (mode == 'hotel5' || mode == 'hotel') ? 'hotel' : mode;

  /// Most recent completion of [task], or null if it has never been done.
  static DateTime? _lastCompletedAt(
    Task task,
    List<TaskCompletion> recentCompletions,
  ) {
    DateTime? latest;
    for (final completion in recentCompletions) {
      if (completion.taskId != task.id) continue;
      if (latest == null || completion.completedAt.isAfter(latest)) {
        latest = completion.completedAt;
      }
    }
    return latest;
  }

  /// True when [task] was done recently enough that it should not be offered
  /// again yet. Applied to every candidate, including fallbacks, so a task can
  /// never be suggested moments after the user completed it.
  static bool _isResting(
    Task task,
    List<TaskCompletion> recentCompletions,
    DateTime now,
  ) {
    final lastCompletion = _lastCompletedAt(task, recentCompletions);
    if (lastCompletion == null) return false;

    // Done today? Don't show it again today.
    if (now.difference(lastCompletion).inDays == 0) return true;

    // Otherwise respect the task's own cooldown.
    return now.difference(lastCompletion).inHours < task.cooldownHours;
  }

  /// Rank a candidate by urgency and the user's priorities.
  static double _scoreTask(Task task, Zone zone, UserPreferences preferences) {
    double score = 0.0;

    // Priority zone bonus
    if (preferences.priorityZones.contains(zone.id)) {
      score += 30.0;
    }

    // Urgency bonus (lower freshness = higher urgency)
    score += (100 - zone.currentFreshness) * 0.5;

    // Impact score
    score += task.impactScore * 0.3;

    // Priority bonus
    score += (4 - zone.priority) * 10.0;

    return score;
  }

  /// Highest-scoring task in [candidates], or null if there are none.
  static Task? _bestOf(
    List<Task> candidates,
    List<Zone> zones,
    UserPreferences preferences,
  ) {
    Task? best;
    double bestScore = double.negativeInfinity;

    for (final task in candidates) {
      final zone = zones.where((z) => z.id == task.zoneId).toList();
      if (zone.isEmpty) continue; // orphaned task; skip rather than throw
      final score = _scoreTask(task, zone.first, preferences);
      if (score > bestScore) {
        bestScore = score;
        best = task;
      }
    }

    return best;
  }

  /// Tasks that belong to the user's mode, fit the time they have, and are not
  /// resting after a recent completion.
  static List<Task> _eligibleTasks({
    required List<Task> allTasks,
    required UserPreferences preferences,
    required List<TaskCompletion> recentCompletions,
    required DateTime now,
  }) {
    final userMode = normalizeMode(preferences.mode);
    return allTasks.where((task) {
      if (normalizeMode(task.category) != userMode) return false;
      if (task.minutes < preferences.preferredMinutesMin ||
          task.minutes > preferences.preferredMinutesMax) {
        return false;
      }
      if (_isResting(task, recentCompletions, now)) return false;
      return true;
    }).toList();
  }

  /// Find the best task for the user right now
  static Task? findBestTask({
    required List<Task> allTasks,
    required List<Zone> zones,
    required UserPreferences preferences,
    required List<TaskCompletion> recentCompletions,
    String? currentWindow,
    DateTime? now,
  }) {
    final moment = now ?? DateTime.now();
    final window = currentWindow ?? TimeWindow.getCurrentWindow();
    final userEnergy = preferences.energyByWindow[window] ?? 'medium';

    final eligible = _eligibleTasks(
      allTasks: allTasks,
      preferences: preferences,
      recentCompletions: recentCompletions,
      now: moment,
    );

    if (eligible.isEmpty) return null;

    // Preferred: the current window is one the user opted into, and the task
    // matches the energy they have in that window.
    if (preferences.selectedWindows.contains(window)) {
      final matchingEnergy =
          eligible.where((task) => task.energy == userEnergy).toList();
      final best = _bestOf(matchingEnergy, zones, preferences);
      if (best != null) return best;
    }

    // Fallback: any eligible task, still cooldown-aware.
    return _bestOf(eligible, zones, preferences);
  }

  /// Get alternative tasks (for swap feature)
  static List<Task> getAlternativeTasks({
    required List<Task> allTasks,
    required List<Zone> zones,
    required UserPreferences preferences,
    required List<TaskCompletion> recentCompletions,
    required Task currentTask,
    int limit = 3,
    DateTime? now,
  }) {
    final moment = now ?? DateTime.now();

    final alternatives = _eligibleTasks(
      allTasks: allTasks,
      preferences: preferences,
      recentCompletions: recentCompletions,
      now: moment,
    ).where((task) => task.id != currentTask.id).toList();

    // Offer the most worthwhile swaps first, not whichever came back first.
    alternatives.sort((a, b) {
      final zoneA = zones.where((z) => z.id == a.zoneId).toList();
      final zoneB = zones.where((z) => z.id == b.zoneId).toList();
      final scoreA = zoneA.isEmpty
          ? double.negativeInfinity
          : _scoreTask(a, zoneA.first, preferences);
      final scoreB = zoneB.isEmpty
          ? double.negativeInfinity
          : _scoreTask(b, zoneB.first, preferences);
      return scoreB.compareTo(scoreA);
    });

    return alternatives.take(limit).toList();
  }
}
