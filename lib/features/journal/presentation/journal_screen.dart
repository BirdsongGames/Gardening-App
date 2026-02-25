import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thrive_garden_planner/core/providers.dart';
import 'package:thrive_garden_planner/models/harvest_entry.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journal = ref.watch(journalProvider);

    if (journal.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Journal')),
        body: const Center(
          child: Text('No harvests logged yet.\nStart harvesting! 🌱', textAlign: TextAlign.center),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Journal')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: journal.length,
        itemBuilder: (context, index) {
          final entry = journal[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                if (entry.imagePath != null)
                  Image.asset(entry.imagePath!, height: 180, width: double.infinity, fit: BoxFit.cover),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.plant.name, style: Theme.of(context).textTheme.titleLarge),
                      Text('${entry.date.toString().split(' ')[0]} • ${entry.quantity} kg'),
                      if (entry.notes.isNotEmpty) Text(entry.notes, style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}