/// Zone model representing a home area
class Zone {
  final String id;
  final String name;
  final int priority; // 1-3, where 1 is highest priority
  final double statusScore; // 0-100, freshness score
  final DateTime? lastCompletedAt;
  final double typicalDecayPerDay; // How much freshness decays per day

  Zone({
    required this.id,
    required this.name,
    required this.priority,
    required this.statusScore,
    this.lastCompletedAt,
    required this.typicalDecayPerDay,
  });

  /// Calculate current freshness based on last completion and decay
  double get currentFreshness {
    if (lastCompletedAt == null) return 0.0;
    
    final daysSince = DateTime.now().difference(lastCompletedAt!).inDays;
    final decay = daysSince * typicalDecayPerDay;
    return (statusScore - decay).clamp(0.0, 100.0);
  }

  /// Get freshness status color (Green/Yellow/Red)
  String get freshnessStatus {
    final freshness = currentFreshness;
    if (freshness >= 70) return 'green';
    if (freshness >= 40) return 'yellow';
    return 'red';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'priority': priority,
        'statusScore': statusScore,
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'typicalDecayPerDay': typicalDecayPerDay,
      };

  factory Zone.fromJson(Map<String, dynamic> json) => Zone(
        id: json['id'] as String,
        name: json['name'] as String,
        priority: json['priority'] as int,
        statusScore: (json['statusScore'] as num).toDouble(),
        lastCompletedAt: json['lastCompletedAt'] != null
            ? DateTime.parse(json['lastCompletedAt'] as String)
            : null,
        typicalDecayPerDay: (json['typicalDecayPerDay'] as num).toDouble(),
      );

  Zone copyWith({
    String? id,
    String? name,
    int? priority,
    double? statusScore,
    DateTime? lastCompletedAt,
    double? typicalDecayPerDay,
  }) =>
      Zone(
        id: id ?? this.id,
        name: name ?? this.name,
        priority: priority ?? this.priority,
        statusScore: statusScore ?? this.statusScore,
        lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
        typicalDecayPerDay: typicalDecayPerDay ?? this.typicalDecayPerDay,
      );
}
