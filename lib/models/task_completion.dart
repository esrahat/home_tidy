/// Task completion record for history tracking
class TaskCompletion {
  final String id;
  final String taskId;
  final String zoneId;
  final DateTime completedAt;
  final int actualMinutes; // Actual time taken

  TaskCompletion({
    required this.id,
    required this.taskId,
    required this.zoneId,
    required this.completedAt,
    required this.actualMinutes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'zoneId': zoneId,
        'completedAt': completedAt.toIso8601String(),
        'actualMinutes': actualMinutes,
      };

  factory TaskCompletion.fromJson(Map<String, dynamic> json) => TaskCompletion(
        id: json['id'] as String,
        taskId: json['taskId'] as String,
        zoneId: json['zoneId'] as String,
        completedAt: DateTime.parse(json['completedAt'] as String),
        actualMinutes: json['actualMinutes'] as int,
      );
}
