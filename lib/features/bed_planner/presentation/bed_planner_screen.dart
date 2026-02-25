import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import 'package:thrive_garden_planner/core/providers.dart';
import 'package:thrive_garden_planner/models/bed.dart';
import 'package:thrive_garden_planner/models/planted_plant.dart';
import 'package:thrive_garden_planner/models/plant.dart';
import 'package:thrive_garden_planner/features/plant_library/presentation/plant_library_screen.dart';

class BedPlannerScreen extends ConsumerStatefulWidget {
  const BedPlannerScreen({super.key});

  @override
  ConsumerState<BedPlannerScreen> createState() => _BedPlannerScreenState();
}

class _BedPlannerScreenState extends ConsumerState<BedPlannerScreen> {
  @override
  void initState() {
    super.initState();
    _setupBedListener();
  }

  void _setupBedListener() {
    ref.listen(bedsProvider, (previous, next) {
      if (next.isNotEmpty && ref.read(currentBedProvider) == null) {
        ref.read(currentBedProvider.notifier).setCurrentBed(next.first);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentBed = ref.watch(currentBedProvider);
    final beds = ref.watch(bedsProvider);   // ← this line makes it reactive

    // Fallback if load finishes after build
    if (currentBed == null && beds.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(currentBedProvider.notifier).setCurrentBed(beds.first);
      });
    }

    if (currentBed == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentBed.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box),
            onPressed: _addNewBed,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _harvestAndReplan(currentBed),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: currentBed.cols,
                  childAspectRatio: 1,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: currentBed.rows * currentBed.cols,
                itemBuilder: (context, index) {
                  final row = index ~/ currentBed.cols;
                  final col = index % currentBed.cols;
                  final planted = currentBed.plantedPlants.firstWhere(
                    (p) => p.row == row && p.col == col,
                    orElse: () => PlantedPlant(
                      id: '',
                      plant: Plant(id: '', name: '', type: '', sowIndoors: '', transplant: '', harvest: '', spacing: '', companions: '', description: '', image: ''),
                      row: -1,
                      col: -1,
                    ),
                  );

                  final isOccupied = planted.id.isNotEmpty;
                  final hasBadCompanion = isOccupied && _hasBadCompanion(currentBed, planted);

                  return GestureDetector(
                    onLongPress: isOccupied ? () => _removePlant(currentBed, row, col) : null,
                    onTap: () => _placePlant(currentBed, row, col),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isOccupied ? _getColorForType(planted.plant.type) : Colors.grey[200],
                        border: Border.all(
                          color: hasBadCompanion ? Colors.red : Colors.grey.shade400,
                          width: hasBadCompanion ? 3 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: isOccupied
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    planted.plant.name,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                                    textAlign: TextAlign.center,
                                  ),
                                  const Icon(Icons.grass, size: 18, color: Colors.white),
                                ],
                              )
                            : const Icon(Icons.add, size: 28, color: Colors.grey),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _placePlant(currentBed, -1, -1),
              icon: const Icon(Icons.add),
              label: const Text('Add Plant to Bed'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'vegetable': return Colors.green;
      case 'herb': return Colors.lightGreen;
      case 'flower': return Colors.pink;
      default: return Colors.blueGrey;
    }
  }

  bool _hasBadCompanion(Bed bed, PlantedPlant planted) {
    final badCompanions = {
      'Tomato': ['Potato'],
      'Potato': ['Tomato'],
      'Basil': ['Cucumber'],
    };
    final badForThis = badCompanions[planted.plant.name] ?? [];
    for (var p in bed.plantedPlants) {
      if (p.id == planted.id) continue;
      if ((p.row - planted.row).abs() <= 1 && (p.col - planted.col).abs() <= 1) {
        if (badForThis.contains(p.plant.name)) return true;
      }
    }
    return false;
  }

  Future<void> _placePlant(Bed bed, int tappedRow, int tappedCol) async {
    final chosenPlant = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(builder: (_) => const PlantLibraryScreen(selectMode: true)),
    );
    if (chosenPlant == null) return;

    final newList = List<PlantedPlant>.from(bed.plantedPlants);
    int finalRow = tappedRow;
    int finalCol = tappedCol;

    // Case 1: User tapped a specific cell
    if (tappedRow != -1 && tappedCol != -1) {
      newList.removeWhere((p) => p.row == tappedRow && p.col == tappedCol);
      finalRow = tappedRow;
      finalCol = tappedCol;
    } 
    // Case 2: "Add Plant to Bed" button - find first empty cell
    else {
      bool foundEmpty = false;
      for (int r = 0; r < bed.rows && !foundEmpty; r++) {
        for (int c = 0; c < bed.cols && !foundEmpty; c++) {
          final isOccupied = newList.any((p) => p.row == r && p.col == c);
          if (!isOccupied) {
            finalRow = r;
            finalCol = c;
            foundEmpty = true;
          }
        }
      }
      if (!foundEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This bed is full! Try harvesting or create a new bed.')),
        );
        return;
      }
    }

    final newPlanted = PlantedPlant(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plant: chosenPlant,
      row: finalRow,
      col: finalCol,
    );

    newList.add(newPlanted);

    final updatedBed = bed.copyWith(plantedPlants: newList);
    ref.read(currentBedProvider.notifier).updateCurrentBed(updatedBed);
    ref.read(bedsProvider.notifier).updateBed(updatedBed);
  }

  void _removePlant(Bed bed, int row, int col) {
    final newList = bed.plantedPlants.where((p) => p.row != row || p.col != col).toList();
    final updatedBed = bed.copyWith(plantedPlants: newList);
    ref.read(currentBedProvider.notifier).updateCurrentBed(updatedBed);
    ref.read(bedsProvider.notifier).updateBed(updatedBed);
  }

  void _harvestAndReplan(Bed bed) {
    final updatedBed = bed.copyWith(plantedPlants: []);
    ref.read(currentBedProvider.notifier).updateCurrentBed(updatedBed);
    ref.read(bedsProvider.notifier).updateBed(updatedBed);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bed harvested! Ready for succession planting 🌱')),
    );
  }

  void _addNewBed() {
    final newBed = Bed(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Bed ${ref.read(bedsProvider).length + 1}',
    );
    ref.read(bedsProvider.notifier).addBed(newBed);
    ref.read(currentBedProvider.notifier).setCurrentBed(newBed);
  }
  
}