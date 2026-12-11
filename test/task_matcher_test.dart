import 'package:flutter_test/flutter_test.dart';
import 'package:home_tidy/models/task.dart';
import 'package:home_tidy/models/task_completion.dart';
import 'package:home_tidy/models/user_preferences.dart';
import 'package:home_tidy/models/zone.dart';
import 'package:home_tidy/services/task_matcher.dart';

Task buildTask({
  required String id,
  required String zoneId,
  String category = 'fresh',
  String energy = 'medium',
  int minutes = 10,
  double impactScore = 20.0,
  int cooldownHours = 24,
}) {
  return Task(
    id: id,
    title: 'Task $id',
    zoneId: zoneId,
    minutes: minutes,
    energy: energy,
    type: 'general',
    steps: const [],
    tags: const [],
    impactScore: impactScore,
    cooldownHours: cooldownHours,
    category: category,
  );
}

Zone buildZone({
  required String id,
  int priority = 2,
  double statusScore = 50.0,
  DateTime? lastCompletedAt,
}) {
  return Zone(
    id: id,
    name: 'Zone $id',
    priority: priority,
    statusScore: statusScore,
    lastCompletedAt: lastCompletedAt,
    typicalDecayPerDay: 5.0,
  );
}

UserPreferences buildPreferences({
  String mode = 'fresh',
  String energy = 'medium',
  List<String>? priorityZones,
}) {
  return UserPreferences(
    selectedWindows: const ['morning'],
    energyByWindow: {'morning': energy},
    preferredMinutesMin: 5,
    preferredMinutesMax: 30,
    priorityZones: priorityZones ?? const [],
    mode: mode,
  );
}

void main() {
  group('normalizeMode', () {
    test('treats hotel and hotel5 as the same mode', () {
      expect(TaskMatcher.normalizeMode('hotel'), 'hotel');
      expect(TaskMatcher.normalizeMode('hotel5'), 'hotel');
      expect(TaskMatcher.normalizeMode('fresh'), 'fresh');
    });
  });

  group('hotel mode', () {
    test('matches a catalogue that spells the mode hotel5 (assets JSON)', () {
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen', category: 'fresh'),
        buildTask(id: 'h1', zoneId: 'kitchen', category: 'hotel5'),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(mode: 'hotel'),
        recentCompletions: const [],
        currentWindow: 'morning',
      );

      expect(best?.id, 'h1');
    });

    test('matches a catalogue that spells the mode hotel (SeedData fallback)',
        () {
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen', category: 'fresh'),
        buildTask(id: 'h1', zoneId: 'kitchen', category: 'hotel'),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(mode: 'hotel'),
        recentCompletions: const [],
        currentWindow: 'morning',
      );

      expect(best?.id, 'h1');
    });

    test('never returns a task from the other mode', () {
      final tasks = [buildTask(id: 'f1', zoneId: 'kitchen', category: 'fresh')];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(mode: 'hotel'),
        recentCompletions: const [],
        currentWindow: 'morning',
      );

      expect(best, isNull);
    });
  });

  group('cooldown', () {
    test('the energy fallback does not re-offer a just-completed task', () {
      final now = DateTime.now();
      // Only one task exists and it does not match the user's energy, so the
      // fallback path is the only one that can fire.
      final tasks = [buildTask(id: 'f1', zoneId: 'kitchen', energy: 'high')];

      final completions = [
        TaskCompletion(
          id: 'c1',
          taskId: 'f1',
          zoneId: 'kitchen',
          completedAt: now.subtract(const Duration(minutes: 10)),
          actualMinutes: 10,
        ),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(energy: 'low'),
        recentCompletions: completions,
        currentWindow: 'morning',
        now: now,
      );

      expect(best, isNull,
          reason: 'a task finished 10 minutes ago must not come back');
    });

    test('falls back to a different task rather than the completed one', () {
      final now = DateTime.now();
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen', energy: 'high'),
        buildTask(id: 'f2', zoneId: 'bathroom', energy: 'high'),
      ];

      final completions = [
        TaskCompletion(
          id: 'c1',
          taskId: 'f1',
          zoneId: 'kitchen',
          completedAt: now.subtract(const Duration(minutes: 10)),
          actualMinutes: 10,
        ),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen'), buildZone(id: 'bathroom')],
        preferences: buildPreferences(energy: 'low'),
        recentCompletions: completions,
        currentWindow: 'morning',
        now: now,
      );

      expect(best?.id, 'f2');
    });

    test('a task is offered again once its cooldown has passed', () {
      final now = DateTime.now();
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen', cooldownHours: 24),
      ];

      final completions = [
        TaskCompletion(
          id: 'c1',
          taskId: 'f1',
          zoneId: 'kitchen',
          completedAt: now.subtract(const Duration(days: 3)),
          actualMinutes: 10,
        ),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(),
        recentCompletions: completions,
        currentWindow: 'morning',
        now: now,
      );

      expect(best?.id, 'f1');
    });

    test('a task completed earlier today is still resting', () {
      final now = DateTime.now();
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen', cooldownHours: 1),
      ];

      final completions = [
        TaskCompletion(
          id: 'c1',
          taskId: 'f1',
          zoneId: 'kitchen',
          completedAt: now.subtract(const Duration(minutes: 90)),
          actualMinutes: 10,
        ),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(),
        recentCompletions: completions,
        currentWindow: 'morning',
        now: now,
      );

      expect(best, isNull);
    });
  });

  group('scoring', () {
    test('prefers a priority zone', () {
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen'),
        buildTask(id: 'f2', zoneId: 'bathroom'),
      ];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen'), buildZone(id: 'bathroom')],
        preferences: buildPreferences(priorityZones: const ['bathroom']),
        recentCompletions: const [],
        currentWindow: 'morning',
      );

      expect(best?.id, 'f2');
    });

    test('respects the user time budget', () {
      final tasks = [buildTask(id: 'f1', zoneId: 'kitchen', minutes: 90)];

      final best = TaskMatcher.findBestTask(
        allTasks: tasks,
        zones: [buildZone(id: 'kitchen')],
        preferences: buildPreferences(),
        recentCompletions: const [],
        currentWindow: 'morning',
      );

      expect(best, isNull);
    });
  });

  group('getAlternativeTasks', () {
    test('excludes the current task and anything in cooldown', () {
      final now = DateTime.now();
      final tasks = [
        buildTask(id: 'f1', zoneId: 'kitchen'),
        buildTask(id: 'f2', zoneId: 'bathroom'),
        buildTask(id: 'f3', zoneId: 'bedroom'),
      ];

      final completions = [
        TaskCompletion(
          id: 'c1',
          taskId: 'f2',
          zoneId: 'bathroom',
          completedAt: now.subtract(const Duration(minutes: 5)),
          actualMinutes: 10,
        ),
      ];

      final alternatives = TaskMatcher.getAlternativeTasks(
        allTasks: tasks,
        zones: [
          buildZone(id: 'kitchen'),
          buildZone(id: 'bathroom'),
          buildZone(id: 'bedroom'),
        ],
        preferences: buildPreferences(),
        recentCompletions: completions,
        currentTask: tasks.first,
        now: now,
      );

      expect(alternatives.map((t) => t.id), ['f3']);
    });
  });
}
