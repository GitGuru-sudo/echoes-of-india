import 'dart:math' as math;

const double earthRadiusMeters = 6371000;

/// Great-circle distance between two points in meters.
double distanceMeters(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  final dLat = _toRadians(latitude2 - latitude1);
  final dLon = _toRadians(longitude2 - longitude1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRadians(latitude1)) *
          math.cos(_toRadians(latitude2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(a)));
}

double _toRadians(double degrees) => degrees * math.pi / 180;
