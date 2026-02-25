import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import '../models/garden.dart';
import '../models/plant.dart';
import '../models/bed.dart';
import '../../models/harvest_entry.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final userZoneProvider = StateProvider<String?>((ref) => null);

final gardenProvider = StateNotifierProvider<GardenNotifier, Garden?>((ref) {
  return GardenNotifier(ref);
});

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref);
});

final plantsProvider = FutureProvider<List<Plant>>((ref) async {
  final String jsonString = await rootBundle.loadString('assets/data/plants.json');
  final List<dynamic> jsonList = json.decode(jsonString);
  return jsonList.map((e) => Plant.fromJson(e as Map<String, dynamic>)).toList();
});

final bedsProvider = StateNotifierProvider<BedsNotifier, List<Bed>>((ref) {
  return BedsNotifier(ref);
});

final currentBedProvider = StateNotifierProvider<CurrentBedNotifier, Bed?>((ref) {
  return CurrentBedNotifier(ref);
});

class BedsNotifier extends StateNotifier<List<Bed>> {
  final Ref ref;
  BedsNotifier(this.ref) : super([]) {
    _loadBeds();
  }

  Future<void> _loadBeds() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final jsonString = prefs.getString('beds');
      print('DEBUG: Saved beds JSON = $jsonString');

      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final allPlants = await ref.read(plantsProvider.future);
        final loadedBeds = jsonList.map((j) => Bed.fromJson(j as Map<String, dynamic>, allPlants)).toList();
        state = loadedBeds;
        print('DEBUG: Loaded ${loadedBeds.length} beds successfully');
      } else {
        print('DEBUG: No saved beds found (first run)');
      }
    } catch (e, stack) {
      print('DEBUG: Load error: $e');
      print('DEBUG: Stack: $stack');
    }
  }

  Future<void> saveBeds() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final json = jsonEncode(state.map((b) => b.toJson()).toList());
      await prefs.setString('beds', json);
      print('DEBUG: Saved ${state.length} beds');
    } catch (e) {
      print('DEBUG: Save error: $e');
    }
  }

  void addBed(Bed bed) {
    state = [...state, bed];
    saveBeds();
  }

  void updateBed(Bed updated) {
    state = state.map((b) => b.id == updated.id ? updated : b).toList();
    saveBeds();
  }
}

class CurrentBedNotifier extends StateNotifier<Bed?> {
  final Ref ref;
  CurrentBedNotifier(this.ref) : super(null);

  void setCurrentBed(Bed bed) => state = bed;
  void updateCurrentBed(Bed updated) => state = updated;
}


class GardenNotifier extends StateNotifier<Garden?> {
  final Ref ref;
  GardenNotifier(this.ref) : super(null) {
    _loadGarden();
  }

  Future<void> _loadGarden() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final jsonString = prefs.getString('currentGarden');
    if (jsonString != null) {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      state = Garden.fromJson(jsonMap);
    }
  }

  Future<void> saveGarden(Garden garden) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString('currentGarden', jsonEncode(garden.toJson()));
    state = garden;
  }
}

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final Ref ref;
  ThemeModeNotifier(this.ref) : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final saved = prefs.getString('themeMode');
    if (saved == 'light') state = ThemeMode.light;
    if (saved == 'dark') state = ThemeMode.dark;
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString('themeMode', mode.name);
  }
}

final journalProvider = StateNotifierProvider<JournalNotifier, List<HarvestEntry>>((ref) {
  return JournalNotifier(ref);
});

class JournalNotifier extends StateNotifier<List<HarvestEntry>> {
  final Ref ref;
  JournalNotifier(this.ref) : super([]) {
    _loadJournal();
  }

  Future<void> _loadJournal() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final jsonString = prefs.getString('journal');
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final allPlants = await ref.read(plantsProvider.future);
      state = jsonList.map((j) => HarvestEntry.fromJson(j, allPlants)).toList();
    }
  }

  Future<void> saveJournal() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString('journal', jsonEncode(state.map((e) => e.toJson()).toList()));
  }

  void addHarvest(HarvestEntry entry) {
    state = [...state, entry];
    saveJournal();
  }
}