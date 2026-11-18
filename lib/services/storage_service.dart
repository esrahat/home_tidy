import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/zone.dart';
import '../models/task.dart';
import '../models/tip.dart';
import '../models/user_preferences.dart';
import '../models/task_completion.dart';
import '../models/tool.dart';
import '../models/mode.dart';
import 'seed_data.dart';

/// Service for local data storage using Hive
class StorageService {
  static const String zonesBox = 'zones';
  static const String tasksBox = 'tasks';
  static const String tipsBox = 'tips';
  static const String preferencesBox = 'preferences';
  static const String completionsBox = 'completions';
  static const String onboardingBox = 'onboarding';
  static const String toolsBox = 'tools';
  static const String modesBox = 'modes';

  static Future<void> init() async {
    await Hive.initFlutter();
    // Open all boxes
    await Hive.openBox(onboardingBox);
    await Hive.openBox(zonesBox);
    await Hive.openBox(tasksBox);
    await Hive.openBox(tipsBox);
    await Hive.openBox(preferencesBox);
    await Hive.openBox(completionsBox);
    await Hive.openBox(toolsBox);
    await Hive.openBox(modesBox);
  }

  /// Check if user has completed onboarding
  static bool hasCompletedOnboarding() {
    final box = Hive.box(onboardingBox);
    return box.get('completed', defaultValue: false) as bool;
  }

  /// Mark onboarding as completed
  static Future<void> setOnboardingCompleted() async {
    final box = Hive.box(onboardingBox);
    await box.put('completed', true);
  }

  /// Initialize seed data if first launch
  static Future<void> initializeSeedData() async {
    // Check if data already exists
    final zonesBox = Hive.box(StorageService.zonesBox);
    if (zonesBox.isEmpty) {
      try {
        // Load from JSON file
        final jsonString = await rootBundle.loadString('assets/data/tasks.json');
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        
        // Load zones from JSON
        final zonesJson = jsonData['zones'] as List;
        for (final zoneJson in zonesJson) {
          final zone = Zone(
            id: zoneJson['id'] as String,
            name: zoneJson['name'] as String,
            priority: (zoneJson['priority'] as num?)?.toInt() ?? 2,
            statusScore: (zoneJson['statusScore'] as num?)?.toDouble() ?? 50.0,
            typicalDecayPerDay: (zoneJson['typicalDecayPerDay'] as num?)?.toDouble() ?? 5.0,
          );
          await zonesBox.put(zone.id, zone.toJson());
        }

        // Load tasks from JSON
        final tasksJson = jsonData['tasks'] as List;
        final tasksBox = Hive.box(StorageService.tasksBox);
        for (final taskJson in tasksJson) {
          final task = Task.fromJson(taskJson as Map<String, dynamic>);
          await tasksBox.put(task.id, task.toJson());
        }

        // Load tools from JSON
        final toolsJson = jsonData['toolsCatalog'] as List;
        final toolsBox = Hive.box(StorageService.toolsBox);
        for (final toolJson in toolsJson) {
          final tool = Tool.fromJson(toolJson as Map<String, dynamic>);
          await toolsBox.put(tool.id, tool.toJson());
        }

        // Load modes from JSON
        final modesJson = jsonData['modes'] as List;
        final modesBox = Hive.box(StorageService.modesBox);
        for (final modeJson in modesJson) {
          final mode = Mode.fromJson(modeJson as Map<String, dynamic>);
          await modesBox.put(mode.id, mode.toJson());
        }

        // Load tips (keep existing seed data for now, or add to JSON later)
        final tips = SeedData.getTips();
        final tipsBox = Hive.box(StorageService.tipsBox);
        for (final tip in tips) {
          await tipsBox.put(tip.id, tip.toJson());
        }
      } catch (e) {
        // Fallback to hardcoded seed data if JSON fails
        final zones = SeedData.getZones();
        final tasks = SeedData.getTasks();
        final tips = SeedData.getTips();

        for (final zone in zones) {
          await zonesBox.put(zone.id, zone.toJson());
        }

        final tasksBox = Hive.box(StorageService.tasksBox);
        for (final task in tasks) {
          await tasksBox.put(task.id, task.toJson());
        }

        final tipsBox = Hive.box(StorageService.tipsBox);
        for (final tip in tips) {
          await tipsBox.put(tip.id, tip.toJson());
        }
      }
    }
  }

  /// Get all zones
  static List<Zone> getZones() {
    final box = Hive.box(zonesBox);
    return box.values
        .map((json) => Zone.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Update zone
  static Future<void> updateZone(Zone zone) async {
    final box = Hive.box(zonesBox);
    await box.put(zone.id, zone.toJson());
  }

  /// Get all tasks
  static List<Task> getTasks() {
    final box = Hive.box(tasksBox);
    return box.values
        .map((json) => Task.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Get all tips
  static List<Tip> getTips() {
    final box = Hive.box(tipsBox);
    return box.values
        .map((json) => Tip.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Get user preferences
  static UserPreferences? getPreferences() {
    final box = Hive.box(preferencesBox);
    final json = box.get('user');
    if (json == null) return null;
    return UserPreferences.fromJson(Map<String, dynamic>.from(json));
  }

  /// Save user preferences
  static Future<void> savePreferences(UserPreferences preferences) async {
    final box = Hive.box(preferencesBox);
    await box.put('user', preferences.toJson());
  }

  /// Get task completions
  static List<TaskCompletion> getCompletions() {
    final box = Hive.box(completionsBox);
    return box.values
        .map((json) =>
            TaskCompletion.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  }

  /// Save task completion
  static Future<void> saveCompletion(TaskCompletion completion) async {
    final box = Hive.box(completionsBox);
    await box.put(completion.id, completion.toJson());

    // Update zone status
    final zones = getZones();
    final zone = zones.firstWhere((z) => z.id == completion.zoneId);
    final task = getTasks().firstWhere((t) => t.id == completion.taskId);
    
    final updatedZone = zone.copyWith(
      statusScore: (zone.statusScore + task.impactScore).clamp(0.0, 100.0),
      lastCompletedAt: completion.completedAt,
    );
    
    await updateZone(updatedZone);
  }

  /// Get all tools
  static List<Tool> getTools() {
    final box = Hive.box(toolsBox);
    return box.values
        .map((json) => Tool.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Get tool by ID
  static Tool? getTool(String toolId) {
    final box = Hive.box(toolsBox);
    final json = box.get(toolId);
    if (json == null) return null;
    return Tool.fromJson(Map<String, dynamic>.from(json));
  }

  /// Get all modes
  static List<Mode> getModes() {
    final box = Hive.box(modesBox);
    return box.values
        .map((json) => Mode.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Get quick essentials for a mode
  static Future<List<String>> getQuickEssentials(String mode) async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/tasks.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      final quickEssentials = jsonData['quickEssentials'] as Map<String, dynamic>;
      return List<String>.from(quickEssentials[mode] as List? ?? []);
    } catch (e) {
      return [];
    }
  }

  /// Get fast tools and tips
  static Future<Map<String, dynamic>> getFastToolsAndTips() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/tasks.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      return jsonData['fastToolsAndTips'] as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }
}
