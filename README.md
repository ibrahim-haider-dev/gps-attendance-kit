# gps_attendance_kit

GPS geofence attendance logic for Flutter apps — the rules behind employee
check-in/check-out, in pure Dart with no platform dependencies.

## What it does

- **Geofence check** — is the employee inside the allowed radius
  (default 100 m) of the workplace?
- **Trust checks** — rejects mocked locations, stale GPS fixes and
  weak-accuracy readings, the three common ways attendance gets faked.
- **Present / late / absent rules** — start time, grace minutes, earliest
  check-in window and an automatic absent deadline.
- **Salary deduction** — one absent day beyond paid leave cuts one day's
  salary (`monthlySalary / workingDays`); late arrivals beyond a free
  allowance cut a fixed fine.

It does **not** read GPS itself. Pair it with any location plugin
(for example [`geolocator`](https://pub.dev/packages/geolocator)) and pass
the coordinates in. Keeping the rules platform-free means Android, iOS and
web all decide identically, and every rule is unit-testable.

## Usage

```dart
import 'package:gps_attendance_kit/gps_attendance_kit.dart';

// 1. Define the workplace fence.
const fence = Geofence(
  centre: GeoPoint(51.507351, -0.127758), // office entrance
  radiusMetres: 100,
);

// 2. On check-in tap, evaluate the GPS reading.
final now = DateTime.now();
final result = fence.evaluate(
  point: GeoPoint(position.latitude, position.longitude),
  accuracyMetres: position.accuracy,
  fixTime: position.timestamp,
  now: now,
  isMocked: position.isMocked,
);

if (result == CheckInResult.allowed) {
  // save the check-in
} else {
  // show why: outsideRadius / weakSignal / staleFix / mockedLocation
}

// 3. Present, late or absent?
const policy = AttendancePolicy(); // 8:00 start, 10 min grace, absent 10:00
final status = policy.statusFor(
  checkInMinutes: AttendancePolicy.minutesOf(now),
  nowMinutes: AttendancePolicy.minutesOf(now),
);

// 4. Month-end deduction.
const deduction = SalaryDeduction(monthlySalary: 50000, workingDays: 25);
final net = deduction.netSalary(absentDays: 3, lateCount: 5);
```

## Security notes

- Never trust the phone clock or GPS alone for payroll. Send the reading to
  your server and re-evaluate there with server time; these rules run
  unchanged in a Dart server or Cloud Function.
- `isMocked` is a hint, not proof — combine it with the accuracy and
  staleness checks, which is what `evaluate` does.

## Tests

```sh
dart test
```

## License

MIT — see [LICENSE](LICENSE).

## Author

Ibrahim Haider — Flutter & Full Stack Developer.
Portfolio: https://ib-creative-tech.vercel.app/
