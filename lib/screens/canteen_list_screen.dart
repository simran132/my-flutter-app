import 'package:flutter/material.dart';
import 'dart:async';

import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../services/app_data.dart';

class CanteenListScreen extends StatefulWidget {
  const CanteenListScreen({super.key});

  @override
  State<CanteenListScreen> createState() => _CanteenListScreenState();
}

class _CanteenListScreenState extends State<CanteenListScreen> {
  final Map<String, double?> _distances = {};
  StreamSubscription<Position>? _positionSubscription;
  double? _lastAccuracy;
  String? _nearestVendorId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocation();
    });
  }

  Future<void> _initLocation() async {
    final appData = context.read<AppData>();
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return; // Location services are not enabled
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) {
      return; // Permissions are denied forever
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _updateDistances(pos.latitude, pos.longitude, pos.accuracy, appData);
      _startPositionStream(appData);
    } catch (_) {
      // ignore errors; distances remain null
    }
  }

  void _startPositionStream(AppData appData) {
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((Position pos) {
      _updateDistances(pos.latitude, pos.longitude, pos.accuracy, appData);
    });
  }

  void _updateDistances(double lat, double lon, double? accuracy, AppData appData) {
    for (final vendor in appData.vendors) {
      final d = Geolocator.distanceBetween(lat, lon, vendor.lat, vendor.lon);
      _distances[vendor.id] = d;
    }

    _nearestVendorId = appData.vendors
        .where((vendor) => _distances[vendor.id] != null)
        .fold<String?>(null, (current, vendor) {
      if (current == null) return vendor.id;
      if ((_distances[vendor.id] ?? double.infinity) <
          (_distances[current] ?? double.infinity)) {
        return vendor.id;
      }
      return current;
    });

    _lastAccuracy = accuracy;
    if (mounted) setState(() {});
  }

  Future<void> _openDirections(double lat, double lon) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=walking',
    );
    await launchUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppData>();
    final vendors = appData.vendors;
    final sortedVendors = [...vendors];
    sortedVendors.sort((a, b) {
      final da = _distances[a.id] ?? double.infinity;
      final db = _distances[b.id] ?? double.infinity;
      return da.compareTo(db);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Canteens & Directions'),
        actions: [
          if (_lastAccuracy != null)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Chip(
                backgroundColor: _lastAccuracy! <= 20
                    ? Colors.green[600]
                    : (_lastAccuracy! <= 100
                        ? Colors.orange[600]
                        : Colors.red[600]),
                label: Text(
                  'GPS ${_lastAccuracy!.toStringAsFixed(0)} m',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_nearestVendorId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.thumb_up, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Recommended nearest canteen: ${appData.vendorById(_nearestVendorId!)?.canteen ?? 'Unknown'} (${_formatDistance(_distances[_nearestVendorId!] ?? 0)})',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: sortedVendors.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, i) {
                final vendor = sortedVendors[i];
                final d = _distances[vendor.id];
                final distanceText = d == null ? 'Distance: unknown' : _formatDistance(d);
                return ListTile(
                  leading: const Icon(
                    Icons.restaurant_menu,
                    color: Colors.blueAccent,
                  ),
                  title: Text(vendor.canteen),
                  subtitle: Text(
                    '${vendor.email}\n(${vendor.lat.toStringAsFixed(4)}, ${vendor.lon.toStringAsFixed(4)})\n$distanceText',
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (vendor.id == _nearestVendorId)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Recommended',
                            style: TextStyle(color: Colors.green),
                          ),
                        ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.directions),
                        label: const Text('Navigate'),
                        onPressed: () => _openDirections(vendor.lat, vendor.lon),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.toStringAsFixed(0)} m';
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}
