/// User preferences model
class UserPreferences {
  final List<String> selectedWindows; // ['morning', 'midday', 'after_work', 'evening', 'before_sleep']
  final Map<String, String> energyByWindow; // {'morning': 'high', ...}
  final int preferredMinutesMin;
  final int preferredMinutesMax;
  final List<String> priorityZones; // Zone IDs
  final bool hasKids;
  final bool hasPets;
  final String messBaseline; // 'low', 'medium', 'high'
  final bool notificationsEnabled;
  final String mode; // 'fresh' or 'hotel' - which mode user prefers

  UserPreferences({
    required this.selectedWindows,
    required this.energyByWindow,
    required this.preferredMinutesMin,
    required this.preferredMinutesMax,
    required this.priorityZones,
    this.hasKids = false,
    this.hasPets = false,
    this.messBaseline = 'medium',
    this.notificationsEnabled = true,
    this.mode = 'fresh', // Default to 'fresh' mode
  });

  Map<String, dynamic> toJson() => {
        'selectedWindows': selectedWindows,
        'energyByWindow': energyByWindow,
        'preferredMinutesMin': preferredMinutesMin,
        'preferredMinutesMax': preferredMinutesMax,
        'priorityZones': priorityZones,
        'hasKids': hasKids,
        'hasPets': hasPets,
        'messBaseline': messBaseline,
        'notificationsEnabled': notificationsEnabled,
        'mode': mode,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
        selectedWindows: List<String>.from(json['selectedWindows'] as List),
        energyByWindow: Map<String, String>.from(json['energyByWindow'] as Map),
        preferredMinutesMin: json['preferredMinutesMin'] as int,
        preferredMinutesMax: json['preferredMinutesMax'] as int,
        priorityZones: List<String>.from(json['priorityZones'] as List),
        hasKids: json['hasKids'] as bool? ?? false,
        hasPets: json['hasPets'] as bool? ?? false,
        messBaseline: json['messBaseline'] as String? ?? 'medium',
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        mode: json['mode'] as String? ?? 'fresh',
      );

  UserPreferences copyWith({
    List<String>? selectedWindows,
    Map<String, String>? energyByWindow,
    int? preferredMinutesMin,
    int? preferredMinutesMax,
    List<String>? priorityZones,
    bool? hasKids,
    bool? hasPets,
    String? messBaseline,
    bool? notificationsEnabled,
    String? mode,
  }) =>
      UserPreferences(
        selectedWindows: selectedWindows ?? this.selectedWindows,
        energyByWindow: energyByWindow ?? this.energyByWindow,
        preferredMinutesMin: preferredMinutesMin ?? this.preferredMinutesMin,
        preferredMinutesMax: preferredMinutesMax ?? this.preferredMinutesMax,
        priorityZones: priorityZones ?? this.priorityZones,
        hasKids: hasKids ?? this.hasKids,
        hasPets: hasPets ?? this.hasPets,
        messBaseline: messBaseline ?? this.messBaseline,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        mode: mode ?? this.mode,
      );
}
