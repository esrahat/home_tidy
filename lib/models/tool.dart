/// Tool model from tools catalog
class Tool {
  final String id;
  final String name;
  final String why;

  Tool({
    required this.id,
    required this.name,
    required this.why,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'why': why,
      };

  factory Tool.fromJson(Map<String, dynamic> json) => Tool(
        id: json['id'] as String,
        name: json['name'] as String,
        why: json['why'] as String,
      );
}
