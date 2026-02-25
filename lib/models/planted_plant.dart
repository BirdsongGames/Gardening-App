import 'plant.dart';

class PlantedPlant {
  final String id;
  final String plantId;
  final Plant plant;
  final int row;
  final int col;

  PlantedPlant({
    required this.id,
    required this.plant,
    required this.row,
    required this.col,
  }) : plantId = plant.id;

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'row': row,
        'col': col,
      };

  factory PlantedPlant.fromJson(Map<String, dynamic> json, List<Plant> allPlants) {
    final plant = allPlants.firstWhere(
      (p) => p.id == json['plantId'],
      orElse: () => Plant(id: '', name: 'Unknown', type: '', sowIndoors: '', transplant: '', harvest: '', spacing: '', companions: '', description: '', image: ''),
    );
    return PlantedPlant(
      id: json['id'],
      plant: plant,
      row: json['row'],
      col: json['col'],
    );
  }
}