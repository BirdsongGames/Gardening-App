import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thrive_garden_planner/core/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = ref.watch(gardenProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(garden?.name ?? 'ThriveGarden Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Center(  // ← NEW
        child: ConstrainedBox(  // ← NEW: prevents stretching on web/desktop
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.eco, size: 80, color: Color(0xFF4A7043)),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome to ${garden?.name ?? "your garden"}!',
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Zone: ${garden?.zone ?? "Not set"}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const Text('Upcoming Tasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No tasks yet — add your first plants!', style: TextStyle(fontStyle: FontStyle.italic)),
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => context.push('/plant-library'),
                    icon: const Icon(Icons.menu_book),
                    label: const Text('Browse Plant Library', style: TextStyle(fontSize: 18)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      backgroundColor: Colors.green.shade700,
                  ),
                  ),
                   const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push('/journal'),
                      icon: const Icon(Icons.book),
                      label: const Text('My Journal', style: TextStyle(fontSize: 18)),
                      ),
                  const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: () => context.push('/bed-planner'),
                    icon: const Icon(Icons.grid_on),
                    label: const Text('Open Visual Bed Planner', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Day 4 complete! 🎉\nThe app now feels like a real product.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}