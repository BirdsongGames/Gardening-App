import 'plant.dart';

class HarvestEntry {
  final String id;
  final Plant plant;
  final DateTime date;
  final double quantity; // in kg or pieces
  final String? imagePath;
  final String notes;

  HarvestEntry({
    required this.id,
    required this.plant,
    required this.date,
    required this.quantity,
    this.imagePath,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plant.id,
        'date': date.toIso8601String(),
        'quantity': quantity,
        'imagePath': imagePath,
        'notes': notes,
      };

  factory HarvestEntry.fromJson(Map<String, dynamic> json, List<Plant> allPlants) {
    final plant = allPlants.firstWhere(
      (p) => p.id == json['plantId'],
      orElse: () => Plant(id: '', name: 'Unknown', type: '', sowIndoors: '', transplant: '', harvest: '', spacing: '', companions: '', description: '', image: ''),
    );
    return HarvestEntry(
      id: json['id'],
      plant: plant,
      date: DateTime.parse(json['date']),
      quantity: json['quantity'].toDouble(),
      imagePath: json['imagePath'],
      notes: json['notes'] ?? '',
    );
  }
}