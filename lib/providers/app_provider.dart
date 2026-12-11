import 'package:flutter/foundation.dart';
import '../models/zone.dart';
import '../models/task.dart';
import '../models/tip.dart';
import '../models/user_preferences.dart';
import '../models/task_completion.dart';
import '../models/tool.dart';
import '../models/mode.dart';
import '../services/storage_service.dart';
import '../services/task_matcher.dart';

/// Main app state provider
class AppProvider with ChangeNotifier {
  List<Zone> _zones = [];
  List<Task> _tasks = [];
  List<Tip> _tips = [];
  UserPreferences? _preferences;
  List<TaskCompletion> _completions = [];
  Task? _currentBestTask;

  List<Zone> get zones => _zones;
  List<Task> get tasks => _tasks;
  List<Tip> get tips => _tips;
  UserPreferences? get preferences => _preferences;
  List<TaskCompletion> get completions => _completions;
  Task? get currentBestTask => _currentBestTask;

  /// Get all tools
  List<Tool> getTools() => StorageService.getTools();

  /// Get tool by ID
  Tool? getTool(String toolId) => StorageService.getTool(toolId);

  /// Get all modes
  List<Mode> getModes() => StorageService.getModes();

  /// Get quick essentials for current mode
  Future<List<String>> getQuickEssentials() async {
    if (_preferences == null) return [];
    final mode = _preferences!.mode == 'hotel' ? 'hotel5' : _preferences!.mode;
    return await StorageService.getQuickEssentials(mode);
  }

  /// Get fast tools and tips
  Future<Map<String, dynamic>> getFastToolsAndTips() async {
    return await StorageService.getFastToolsAndTips();
  }

  /// Initialize app data
  Future<void> initialize() async {
    await StorageService.init();
    await StorageService.initializeSeedData();
    
    _zones = StorageService.getZones();
    _tasks = StorageService.getTasks();
    _tips = StorageService.getTips();
    _preferences = StorageService.getPreferences();
    _completions = StorageService.getCompletions();
    
    if (_preferences != null) {
      _updateBestTask();
    }
    
    notifyListeners();
  }

  /// Update best task recommendation
  void _updateBestTask() {
    if (_preferences == null) return;
    
    _currentBestTask = TaskMatcher.findBestTask(
      allTasks: _tasks,
      zones: _zones,
      preferences: _preferences!,
      recentCompletions: _completions,
    );
    
    notifyListeners();
  }

  /// Save user preferences
  Future<void> savePreferences(UserPreferences preferences) async {
    _preferences = preferences;
    await StorageService.savePreferences(preferences);
    _updateBestTask();
    notifyListeners();
  }

  /// Complete a task
  Future<void> completeTask(Task task, int actualMinutes) async {
    final completion = TaskCompletion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      taskId: task.id,
      zoneId: task.zoneId,
      completedAt: DateTime.now(),
      actualMinutes: actualMinutes,
    );

    await StorageService.saveCompletion(completion);
    _completions = StorageService.getCompletions();
    _zones = StorageService.getZones();
    _updateBestTask();
    notifyListeners();
  }

  /// Get alternative tasks for swap
  List<Task> getAlternativeTasks(Task currentTask) {
    if (_preferences == null) return [];
    
    return TaskMatcher.getAlternativeTasks(
      allTasks: _tasks,
      zones: _zones,
      preferences: _preferences!,
      recentCompletions: _completions,
      currentTask: currentTask,
    );
  }

  /// Refresh best task
  void refreshBestTask() {
    _updateBestTask();
  }

  /// Calculate progress based on mode (fresh or hotel)
  /// Returns percentage (0-100) based on completed tasks in the selected mode
  double getProgressForMode(String mode) {
    if (_preferences == null) return 0.0;
    
    // The catalogue spells the premium mode 'hotel5' (assets/data/tasks.json)
    // or 'hotel' (SeedData fallback); normalise both sides so progress counts
    // either way.
    final taskMode = TaskMatcher.normalizeMode(mode);

    // Get all tasks for this mode
    final modeTasks = _tasks
        .where((task) => TaskMatcher.normalizeMode(task.category) == taskMode)
        .toList();
    if (modeTasks.isEmpty) return 0.0;
    
    // Get tasks completed recently (within last 7 days)
    final completedTaskIds = _completions
        .where((c) {
          final daysSince = DateTime.now().difference(c.completedAt).inDays;
          return daysSince <= 7;
        })
        .map((c) => c.taskId)
        .toSet();
    
    // Count completed tasks in this mode
    final completedInMode = modeTasks
        .where((task) => completedTaskIds.contains(task.id))
        .length;
    
    // Calculate percentage
    return (completedInMode / modeTasks.length * 100).clamp(0.0, 100.0);
  }
}
