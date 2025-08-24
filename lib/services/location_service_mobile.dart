import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

Future<GeoPoint?> getCurrentGeoPoint(BuildContext context) async {
  final latLng = await getCurrentLatLng(context);
  if (latLng == null) return null;
  return GeoPoint(latLng.lat, latLng.lng);
}

Future<LatLng?> getCurrentLatLng(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);

  // 1) Ensure location services are enabled
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Location services are disabled. Please enable them.')),
    );
    return null;
  }

  // 2) Check permission state and request if needed
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location permissions are denied')),
      );
      return null;
    }
  }

  // 3) Permanently denied
  if (permission == LocationPermission.deniedForever) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Location permissions are permanently denied. Open settings to enable.')),
    );
    return null;
  }

  // 4) Get current position
  final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  return LatLng(pos.latitude, pos.longitude);
}
