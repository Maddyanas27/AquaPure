import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../services/location_service.dart';

class MapPick {
  final LatLng point;
  final String? address;
  const MapPick(this.point, this.address);
}

/// Tap the OpenStreetMap map to drop a pin, then confirm.
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  static const _chennai = LatLng(13.0827, 80.2707);

  final _map = MapController();
  LatLng? _pin;
  bool _locating = false;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _pin = widget.initial;
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    try {
      final here = await LocationService.current();
      setState(() => _pin = here);
      _map.move(here, 16);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _confirm() async {
    setState(() => _confirming = true);
    final address = await LocationService.addressFor(_pin!);
    if (!mounted) return;
    Navigator.of(context).pop(MapPick(_pin!, address));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick service location')),
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: widget.initial ?? _chennai,
            initialZoom: widget.initial == null ? 12 : 16,
            onTap: (_, p) => setState(() => _pin = p),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.califnco.aquapure',
            ),
            if (_pin != null)
              MarkerLayer(markers: [
                Marker(
                  point: _pin!,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: Icon(Icons.location_on, size: 48, color: Theme.of(context).colorScheme.primary),
                ),
              ]),
            SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors'),
          ],
        ),
        if (_pin == null)
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: const Text('Tap the map to place a pin, or use your current location.'),
              ),
            ),
          ),
        Positioned(
          right: 16,
          bottom: 100,
          child: FloatingActionButton(
            heroTag: 'locate',
            onPressed: _locating ? null : _useMyLocation,
            child: _locating
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Icon(Icons.my_location),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _pin == null || _confirming ? null : _confirm,
            child: _confirming
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Text('Use this location'),
          ),
        ),
      ),
    );
  }
}
