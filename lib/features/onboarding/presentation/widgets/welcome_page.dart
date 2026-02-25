import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WelcomePage extends ConsumerWidget {
  final VoidCallback onNext;
  const WelcomePage({super.key, required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(  // ← NEW
      child: ConstrainedBox(  // ← NEW: limits width on desktop/web
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_florist, size: 180, color: Color(0xFF4A7043)),
              const SizedBox(height: 40),
              Text(
                'Welcome to ThriveGarden Planner',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'The free garden scheduler that actually knows your zone and your beds.',
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              FilledButton(
                onPressed: onNext,
                child: const Text('Let\'s get started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}