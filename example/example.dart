import 'package:gps_attendance_kit/gps_attendance_kit.dart';

void main() {
  // 1. Define the workplace fence (office entrance, 100 m radius).
  const fence = Geofence(
    centre: GeoPoint(51.507351, -0.127758),
    radiusMetres: 100,
  );

  // 2. When the employee taps "Check in", pass the GPS reading in.
  //    (Read the position with any location plugin, e.g. geolocator.)
  final now = DateTime.now();
  final result = fence.evaluate(
    point: const GeoPoint(51.507500, -0.127600),
    accuracyMetres: 15,
    fixTime: now,
    now: now,
  );
  print('Check-in: $result'); // CheckInResult.allowed

  // 3. Decide present / late / absent from the clock.
  const policy = AttendancePolicy();
  final status = policy.statusFor(
    checkInMinutes: AttendancePolicy.minutesOf(now),
    nowMinutes: AttendancePolicy.minutesOf(now),
  );
  print('Status: $status');

  // 4. At month end, calculate the deduction automatically.
  const deduction = SalaryDeduction(monthlySalary: 50000, workingDays: 25);
  print('Net salary: Rs ${deduction.netSalary(absentDays: 3, lateCount: 5)}');
}
