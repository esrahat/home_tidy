/// Mode model (Fresh Home or 5-Star Hotel)
class Mode {
  final String id;
  final String name;
  final bool isPremium;
  final String description;

  Mode({
    required this.id,
    required this.name,
    required this.isPremium,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isPremium': isPremium,
        'description': description,
      };

  factory Mode.fromJson(Map<String, dynamic> json) => Mode(
        id: json['id'] as String,
        name: json['name'] as String,
        isPremium: json['isPremium'] as bool,
        description: json['description'] as String,
      );
}
