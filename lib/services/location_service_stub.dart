import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'location_service.dart';

Future<GeoPoint?> getCurrentGeoPoint(BuildContext context) async {
  // Stub returns null; platform-specific files provide real impls
  return null;
}

Future<LatLng?> getCurrentLatLng(BuildContext context) async {
  // Stub returns null on unsupported platforms
  return null;
}
