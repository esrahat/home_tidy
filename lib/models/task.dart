/// Task model representing a cleaning task
class Task {
  final String id;
  final String title;
  final String zoneId;
  final int minutes; // Estimated duration
  final String energy; // 'high', 'medium', 'low'
  final String type; // Task category
  final List<String> steps; // Step-by-step instructions
  final List<String> tags; // Searchable tags
  final double impactScore; // 0-100, how much this improves freshness
  final int cooldownHours; // Hours before this task can be suggested again
  final String category; // 'fresh' or 'hotel' - what type of task this is
  final String frequency; // 'daily', 'weekly', 'as_needed'
  final List<String> proNotes; // Professional cleaning tips
  final List<String> toolIds; // Tool IDs from tools catalog
  final String level; // 'core' or 'upgrade'

  Task({
    required this.id,
    required this.title,
    required this.zoneId,
    required this.minutes,
    required this.energy,
    required this.type,
    required this.steps,
    required this.tags,
    required this.impactScore,
    required this.cooldownHours,
    this.category = 'fresh', // Default to 'fresh', can be 'hotel5'
    this.frequency = 'as_needed',
    this.proNotes = const [],
    this.toolIds = const [],
    this.level = 'core',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'zoneId': zoneId,
        'minutes': minutes,
        'energy': energy,
        'type': type,
        'steps': steps,
        'tags': tags,
        'impactScore': impactScore,
        'cooldownHours': cooldownHours,
        'category': category,
        'frequency': frequency,
        'proNotes': proNotes,
        'toolIds': toolIds,
        'level': level,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        zoneId: json['zoneId'] as String,
        minutes: json['minutes'] as int,
        energy: _normalizeEnergy(json['energy'] as String),
        type: json['type'] as String? ?? 'general',
        steps: json['steps'] != null
            ? List<String>.from(json['steps'] as List)
            : [],
        tags: json['tags'] != null
            ? List<String>.from(json['tags'] as List)
            : [],
        impactScore: (json['impactScore'] as num?)?.toDouble() ?? 20.0,
        cooldownHours: json['cooldownHours'] as int? ?? 24,
        category: json['mode'] as String? ?? json['category'] as String? ?? 'fresh',
        frequency: json['frequency'] as String? ?? 'as_needed',
        proNotes: json['proNotes'] != null
            ? List<String>.from(json['proNotes'] as List)
            : [],
        toolIds: json['toolIds'] != null
            ? List<String>.from(json['toolIds'] as List)
            : [],
        level: json['level'] as String? ?? 'core',
      );

  /// Normalize energy values from JSON ('med' -> 'medium')
  static String _normalizeEnergy(String energy) {
    switch (energy.toLowerCase()) {
      case 'med':
        return 'medium';
      case 'low':
      case 'medium':
      case 'high':
        return energy.toLowerCase();
      default:
        return 'medium';
    }
  }
}
