import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

bool _isSecureContext() {
  // On web, Geolocation requires HTTPS or localhost
  try {
    final loc = Uri.base;
    if (loc.host == 'localhost' || loc.host == '127.0.0.1') return true;
    return loc.scheme == 'https';
  } catch (_) {
    return true; // best-effort
  }
}

Future<GeoPoint?> getCurrentGeoPoint(BuildContext context) async {
  final ll = await getCurrentLatLng(context);
  if (ll == null) return null;
  return GeoPoint(ll.lat, ll.lng);
}

Future<LatLng?> getCurrentLatLng(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);

  if (!_isSecureContext()) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Enable HTTPS (or use localhost) to access location on Web.')),
    );
    return null;
  }

  if (!await Geolocator.isLocationServiceEnabled()) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Location services are disabled. Please enable them.')),
    );
    return null;
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location permission denied.')),
      );
      return null;
    }
  }
  if (permission == LocationPermission.deniedForever) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Location permission permanently denied.')),
    );
    return null;
  }

  final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  return LatLng(pos.latitude, pos.longitude);
}
