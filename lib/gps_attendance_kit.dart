/// GPS geofence attendance logic for Flutter apps.
///
/// The core is pure Dart: give it a workplace location, a radius and the
/// employee's current GPS position, and it decides whether check-in is
/// allowed, whether the employee is late, and what deduction applies.
///
/// This package does not read GPS itself — pair it with any location plugin
/// (for example `geolocator`) and pass the coordinates in. That keeps the
/// rules identical on Android, iOS and web, and easy to unit test.
library gps_attendance_kit;

export 'src/attendance_policy.dart';
export 'src/geofence.dart';
export 'src/salary_deduction.dart';
