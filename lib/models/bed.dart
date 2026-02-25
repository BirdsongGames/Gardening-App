import 'planted_plant.dart';
import 'plant.dart';

class Bed {
  final String id;
  final String name;
  final int rows;
  final int cols;
  final List<PlantedPlant> plantedPlants;

  Bed({
    required this.id,
    required this.name,
    this.rows = 4,
    this.cols = 8,
    List<PlantedPlant>? plantedPlants,
  }) : plantedPlants = plantedPlants ?? [];

  Bed copyWith({List<PlantedPlant>? plantedPlants}) {
    return Bed(
      id: id,
      name: name,
      rows: rows,
      cols: cols,
      plantedPlants: plantedPlants ?? this.plantedPlants,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rows': rows,
        'cols': cols,
        'plantedPlants': plantedPlants.map((p) => {
              'id': p.id,
              'plantId': p.plant.id,
              'row': p.row,
              'col': p.col,
            }).toList(),
      };

  factory Bed.fromJson(Map<String, dynamic> json, List<Plant> allPlants) {
  final plantedList = (json['plantedPlants'] as List<dynamic>? ?? []).map((p) {
    return PlantedPlant.fromJson(p as Map<String, dynamic>, allPlants);
  }).toList();

  return Bed(
    id: json['id'],
    name: json['name'],
    rows: json['rows'],
    cols: json['cols'],
    plantedPlants: plantedList,
  );
}
}