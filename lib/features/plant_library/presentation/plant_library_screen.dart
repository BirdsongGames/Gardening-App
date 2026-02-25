import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thrive_garden_planner/core/providers.dart';
import 'plant_detail_screen.dart';
import 'package:thrive_garden_planner/models/plant.dart';

class PlantLibraryScreen extends ConsumerStatefulWidget {
  final bool selectMode;   // ← NEW: allows returning a plant when opened from the grid
  const PlantLibraryScreen({super.key, this.selectMode = false});

  @override
  ConsumerState<PlantLibraryScreen> createState() => _PlantLibraryScreenState();
}

class _PlantLibraryScreenState extends ConsumerState<PlantLibraryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final plantsAsync = ref.watch(plantsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Plant Library')),
      body: plantsAsync.when(
        data: (plants) {
          final filtered = plants.where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.type.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search plants...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final plant = filtered[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Image.network(plant.image, width: 60, height: 60, fit: BoxFit.cover),
                        title: Text(plant.name),
                        subtitle: Text('${plant.type} • ${plant.harvest}'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          if (widget.selectMode) {
                            // ← NEW: when opened from the grid, return the plant
                            Navigator.pop(context, plant);
                          } else {
                            // normal detail view
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlantDetailScreen(plant: plant),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading plants: $e')),
      ),
    );
  }
}