import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:thrive_garden_planner/core/providers.dart';
import 'package:thrive_garden_planner/models/garden.dart';

class GardenSetupPage extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  const GardenSetupPage({super.key, required this.onComplete});

  @override
  ConsumerState<GardenSetupPage> createState() => _GardenSetupPageState();
}

class _GardenSetupPageState extends ConsumerState<GardenSetupPage> {
  final _nameController = TextEditingController(text: 'My Backyard Garden');

  @override
  Widget build(BuildContext context) {
    final zone = ref.watch(userZoneProvider);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.park, size: 120, color: Color(0xFF4A7043)),
              const SizedBox(height: 32),
              Text(
                'Your zone is $zone!',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'What do you call your garden?',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () async {
                  if (_nameController.text.trim().isEmpty) return;
                  final newGarden = Garden(
                    name: _nameController.text.trim(),
                    zone: zone ?? 'Unknown',
                  );
                  await ref.read(gardenProvider.notifier).saveGarden(newGarden);
                  widget.onComplete();
                },
                child: const Text('Create My Garden & Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}