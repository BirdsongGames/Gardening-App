import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thrive_garden_planner/features/onboarding/presentation/onboarding_screen.dart';
import 'package:thrive_garden_planner/features/home/presentation/home_screen.dart';
import 'package:thrive_garden_planner/features/settings/presentation/settings_screen.dart';
import 'package:thrive_garden_planner/features/plant_library/presentation/plant_library_screen.dart';
import 'package:thrive_garden_planner/features/bed_planner/presentation/bed_planner_screen.dart';
import 'package:thrive_garden_planner/features/journal/presentation/journal_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/plant-library',
        builder: (context, state) => const PlantLibraryScreen(),
      ),
      GoRoute(
        path: '/bed-planner',
        builder: (context, state) => const BedPlannerScreen(),
      ),
      GoRoute(
        path: '/journal',
        builder: (context, state) => const JournalScreen(),
      ),
    ],
  );
});