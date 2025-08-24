import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'location_service_stub.dart'
  if (dart.library.io) 'location_service_mobile.dart'
  if (dart.library.html) 'location_service_web.dart' as impl;

class LatLng {
  final double lat;
  final double lng;
  const LatLng(this.lat, this.lng);
}

class LocationService {
  static Future<GeoPoint?> getCurrentGeoPoint(BuildContext context) =>
      impl.getCurrentGeoPoint(context);

  static Future<LatLng?> getCurrentLatLng(BuildContext context) =>
      impl.getCurrentLatLng(context);
}
