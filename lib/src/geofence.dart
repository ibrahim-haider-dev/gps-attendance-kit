import 'dart:math' as math;

/// A latitude/longitude pair.
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

/// Why a check-in was accepted or rejected.
enum CheckInResult {
  /// Inside the radius with a trustworthy GPS fix.
  allowed,

  /// Outside the allowed radius.
  outsideRadius,

  /// GPS accuracy is too poor to trust the position.
  weakSignal,

  /// The GPS fix is too old (stale) to trust.
  staleFix,

  /// The device reports a mocked/fake location.
  mockedLocation,
}

/// A circular geofence around a workplace or site.
class Geofence {
  /// Centre of the fence (for example the office entrance).
  final GeoPoint centre;

  /// Allowed radius in metres. 100 m works well for an office or site.
  final double radiusMetres;

  /// Maximum acceptable GPS accuracy in metres. Fixes worse than this are
  /// rejected so nobody checks in from far away on a vague position.
  final double maxAccuracyMetres;

  /// Maximum age of a GPS fix before it is considered stale.
  final Duration maxFixAge;

  const Geofence({
    required this.centre,
    this.radiusMetres = 100,
    this.maxAccuracyMetres = 50,
    this.maxFixAge = const Duration(seconds: 60),
  });

  /// Great-circle distance in metres between two points (Haversine).
  static double distanceMetres(GeoPoint a, GeoPoint b) {
    const earthRadius = 6371000.0;
    final dLat = _toRadians(b.latitude - a.latitude);
    final dLng = _toRadians(b.longitude - a.longitude);
    final lat1 = _toRadians(a.latitude);
    final lat2 = _toRadians(b.latitude);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * earthRadius * math.asin(math.sqrt(h));
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  /// Distance from [point] to the fence centre, in metres.
  double distanceFromCentre(GeoPoint point) => distanceMetres(centre, point);

  /// True when [point] is inside the radius (accuracy not considered).
  bool contains(GeoPoint point) => distanceFromCentre(point) <= radiusMetres;

  /// Full check-in decision for one GPS reading.
  ///
  /// [accuracyMetres] is the horizontal accuracy reported by the device,
  /// [fixTime] is when the position was measured, [now] is the current time
  /// (pass the server time when you have it — never trust the phone clock
  /// alone for payroll), and [isMocked] is the platform's mock-location flag.
  CheckInResult evaluate({
    required GeoPoint point,
    required double accuracyMetres,
    required DateTime fixTime,
    required DateTime now,
    bool isMocked = false,
  }) {
    if (isMocked) return CheckInResult.mockedLocation;
    if (now.difference(fixTime) > maxFixAge) return CheckInResult.staleFix;
    if (accuracyMetres > maxAccuracyMetres) return CheckInResult.weakSignal;
    if (!contains(point)) return CheckInResult.outsideRadius;
    return CheckInResult.allowed;
  }
}
