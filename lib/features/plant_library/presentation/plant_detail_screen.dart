import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:thrive_garden_planner/core/providers.dart';
import 'package:thrive_garden_planner/models/plant.dart';
import 'package:thrive_garden_planner/models/harvest_entry.dart';

class PlantDetailScreen extends ConsumerWidget {
  final Plant plant;
  const PlantDetailScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(plant.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(plant.image, height: 220, width: double.infinity, fit: BoxFit.cover),
            const SizedBox(height: 24),
            Text(plant.name, style: Theme.of(context).textTheme.headlineMedium),
            Text(plant.type, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            _infoRow('Sow Indoors', plant.sowIndoors),
            _infoRow('Transplant', plant.transplant),
            _infoRow('Harvest', plant.harvest),
            _infoRow('Spacing', plant.spacing),
            _infoRow('Good Companions', plant.companions),
            const SizedBox(height: 24),
            Text('About', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(plant.description),
            const SizedBox(height: 40),
            FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${plant.name} added to your garden! 🌱')),
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('Add to My Garden'),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
            ),
            FilledButton.icon(
  onPressed: () async {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.camera); // or ImageSource.gallery
    if (pickedFile == null) return;

    final quantity = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How much did you harvest?'),
        content: TextField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'kg or count'),
          onSubmitted: (v) => Navigator.pop(context, double.tryParse(v)),
        ),
      ),
    );

    if (quantity == null) return;

    final entry = HarvestEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plant: plant,
      date: DateTime.now(),
      quantity: quantity,
      imagePath: pickedFile.path,
      notes: '',
    );
    ref.read(journalProvider.notifier).addHarvest(entry);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${plant.name} harvest logged! 📸')),
    );
  },
  icon: const Icon(Icons.camera_alt),
  label: const Text('Log Harvest with Photo'),
),
const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}