class Garden {
  final String name;
  final String zone;
  final DateTime createdAt;

  Garden({
    required this.name,
    required this.zone,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'name': name,
        'zone': zone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Garden.fromJson(Map<String, dynamic> json) => Garden(
        name: json['name'],
        zone: json['zone'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}