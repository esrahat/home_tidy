/// Tip model representing a cleaning tip
class Tip {
  final String id;
  final String title;
  final String? zoneId; // null means applies to all zones
  final int? duration; // Optional duration filter
  final List<String> contentBullets; // Tip content
  final List<String> tags; // Searchable tags

  Tip({
    required this.id,
    required this.title,
    this.zoneId,
    this.duration,
    required this.contentBullets,
    required this.tags,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'zoneId': zoneId,
        'duration': duration,
        'contentBullets': contentBullets,
        'tags': tags,
      };

  factory Tip.fromJson(Map<String, dynamic> json) => Tip(
        id: json['id'] as String,
        title: json['title'] as String,
        zoneId: json['zoneId'] as String?,
        duration: json['duration'] as int?,
        contentBullets: List<String>.from(json['contentBullets'] as List),
        tags: List<String>.from(json['tags'] as List),
      );
}
