import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thrive_garden_planner/core/providers.dart';
import '../../../services/hardiness_zone_service.dart';
import '../../../services/location_service.dart';

class ZipInputPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  const ZipInputPage({super.key, required this.onNext});

  @override
  ConsumerState<ZipInputPage> createState() => _ZipInputPageState();
}

class _ZipInputPageState extends ConsumerState<ZipInputPage> {
  final _inputController = TextEditingController();
  String _selectedCountry = 'US';
  bool _isLoading = false;
  String? _error;

  final List<String> _countries = ['US', 'DE', 'FR', 'GB', 'IT', 'ES', 'NL', 'BE', 'AT', 'CH', 'SE', 'NO', 'DK', 'FI', 'IE', 'CA', 'AU', 'JP', 'BR', 'IN'];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('What\'s your location?', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('We\'ll calculate your exact USDA-equivalent hardiness zone'),
              const SizedBox(height: 32),

              DropdownButtonFormField<String>(
                value: _selectedCountry,
                decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()),
                items: _countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCountry = v!),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  labelText: _selectedCountry == 'US' ? 'ZIP Code (5 digits)' : 'Postal Code',
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_error != null) Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _isLoading ? null : _lookupByInput,
                      child: const Text('Search by Code'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _useCurrentLocation,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Use My Location'),
                    ),
                  ),
                ],
              ),
              if (_isLoading) const Padding(
                padding: EdgeInsets.only(top: 16),
                child: CircularProgressIndicator(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _lookupByInput() async {
    setState(() { _isLoading = true; _error = null; });
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() { _error = 'Please enter a code'; _isLoading = false; });
      return;
    }

    final zoneService = ref.read(hardinessZoneServiceProvider);
    String? zone;

    if (_selectedCountry == 'US' && RegExp(r'^\d{5}$').hasMatch(input)) {
      zone = await zoneService.getZoneFromZip(input);
    } else {
      final locationService = ref.read(locationServiceProvider);
      final latLon = await locationService.getLatLonFromPostal(input, _selectedCountry);
      if (latLon != null) {
        zone = await zoneService.getGlobalZoneFromLatLon(latLon['lat']!, latLon['lon']!);
      }
    }

    if (zone != null) {
      ref.read(userZoneProvider.notifier).state = zone;
      widget.onNext();
    } else {
      setState(() => _error = 'Could not find zone. Try another code or use location.');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _useCurrentLocation() async {
    debugPrint('🔵 Use My Location button pressed'); // ← debug line
    setState(() { _isLoading = true; _error = null; });

    final locationService = ref.read(locationServiceProvider);
    final position = await locationService.getCurrentLocation();

    if (position == null) {
      setState(() { _error = 'Could not get location. Check permissions or try on mobile.'; _isLoading = false; });
      debugPrint('❌ No position returned');
      return;
    }

    debugPrint('✅ Got position: ${position.latitude}, ${position.longitude}');

    final locationInfo = await locationService.getLocationInfo(position.latitude, position.longitude);
    final zoneService = ref.read(hardinessZoneServiceProvider);
    String? zone;

    if (locationInfo != null && locationInfo['country_code']?.toLowerCase() == 'us') {
      final zip = locationInfo['postcode'] ?? '';
      if (zip.isNotEmpty) zone = await zoneService.getZoneFromZip(zip);
    } else {
      zone = await zoneService.getGlobalZoneFromLatLon(position.latitude, position.longitude);
    }

    if (zone != null) {
      ref.read(userZoneProvider.notifier).state = zone;
      widget.onNext();
      debugPrint('✅ Zone found: $zone');
    } else {
      setState(() => _error = 'Could not determine zone from location.');
      debugPrint('❌ No zone returned');
    }
    setState(() => _isLoading = false);
  }
}