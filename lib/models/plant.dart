class Plant {
  final String id;
  final String name;
  final String type;
  final String sowIndoors;
  final String transplant;
  final String harvest;
  final String spacing;
  final String companions;
  final String description;
  final String image;

  Plant({
    required this.id,
    required this.name,
    required this.type,
    required this.sowIndoors,
    required this.transplant,
    required this.harvest,
    required this.spacing,
    required this.companions,
    required this.description,
    required this.image,
  });

  factory Plant.fromJson(Map<String, dynamic> json) => Plant(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        sowIndoors: json['sowIndoors'],
        transplant: json['transplant'],
        harvest: json['harvest'],
        spacing: json['spacing'],
        companions: json['companions'],
        description: json['description'],
        image: json['image'],
      );
}