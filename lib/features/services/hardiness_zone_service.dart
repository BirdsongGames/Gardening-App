import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'location_service.dart';

final hardinessZoneServiceProvider = Provider<HardinessZoneService>((ref) {
  return HardinessZoneService(ref);
});

class HardinessZoneService {
  final Ref ref;
  HardinessZoneService(this.ref);

  Future<String?> getZoneFromZip(String zip) async {
    final url = Uri.parse('https://phzmapi.org/$zip.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['zone'] as String?;
      }
    } catch (_) {}
    return null; // fallback handled in UI
  }

  Future<String?> getGlobalZoneFromLatLon(double lat, double lon) async {
    final cacheKey = '${(lat * 10).round()}_${(lon * 10).round()}';
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('zone_$cacheKey');
    if (cached != null) return cached;

    final now = DateTime.now();
    final endDate = DateTime(now.year - 1, 1, 1);
    final startDate = DateTime(endDate.year - 30, 1, 1);
    final startStr = '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-01';
    final endStr = '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-01';

    final url = Uri.parse(
      'https://archive-api.open-meteo.com/v1/archive?latitude=$lat&longitude=$lon&start_date=$startStr&end_date=$endStr&daily=temperature_2m_min&timezone=auto',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) return null;

    final data = json.decode(response.body);
    final dailyMins = (data['daily']['temperature_2m_min'] as List)
        .map((t) => double.tryParse(t.toString()) ?? 0.0)
        .toList();

    if (dailyMins.isEmpty) return null;

    // Your exact annual extreme min calculation
    double sumExtremeMins = 0;
    int yearCount = 0;
    double currentYearMin = double.infinity;
    int currentYear = startDate.year;

    // Simplified version of your loop (works with the API data)
    for (int i = 0; i < dailyMins.length; i++) {
      final date = DateTime.parse((data['daily']['time'] as List)[i]);
      final minTemp = dailyMins[i];
      if (date.year != currentYear) {
        if (currentYearMin != double.infinity) {
          sumExtremeMins += currentYearMin;
          yearCount++;
        }
        currentYear = date.year;
        currentYearMin = double.infinity;
      }
      if (minTemp < currentYearMin) currentYearMin = minTemp;
    }
    if (currentYearMin != double.infinity) {
      sumExtremeMins += currentYearMin;
      yearCount++;
    }

    final avgExtremeMinC = sumExtremeMins / yearCount;
    final avgExtremeMinF = avgExtremeMinC * 9 / 5 + 32;

    final baseZone = ((avgExtremeMinF + 50) / 10).floor() + 1;
    final remainder = (avgExtremeMinF + 50) % 10;
    final subZone = remainder < 5 ? 'a' : 'b';
    final zone = '${baseZone.clamp(3, 11)}$subZone';

    await prefs.setString('zone_$cacheKey', zone);
    return zone;
  }
}