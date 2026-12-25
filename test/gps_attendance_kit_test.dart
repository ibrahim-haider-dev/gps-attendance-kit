import 'package:gps_attendance_kit/gps_attendance_kit.dart';
import 'package:test/test.dart';

void main() {
  group('Geofence', () {
    // An office entrance in London.
    const office = GeoPoint(51.507351, -0.127758);
    const fence = Geofence(centre: office, radiusMetres: 100);

    test('distance to itself is zero', () {
      expect(Geofence.distanceMetres(office, office), closeTo(0, 0.001));
    });

    test('a point ~55 m north is inside a 100 m fence', () {
      const near = GeoPoint(51.507851, -0.127758);
      expect(fence.contains(near), isTrue);
    });

    test('a point ~1.1 km north is outside', () {
      const far = GeoPoint(51.517351, -0.127758);
      expect(fence.contains(far), isFalse);
    });

    test('evaluate allows a fresh, accurate, inside fix', () {
      final now = DateTime(2026, 12, 25, 8, 5);
      final result = fence.evaluate(
        point: office,
        accuracyMetres: 12,
        fixTime: now.subtract(const Duration(seconds: 5)),
        now: now,
      );
      expect(result, CheckInResult.allowed);
    });

    test('evaluate rejects mocked, stale and weak fixes', () {
      final now = DateTime(2026, 12, 25, 8, 5);
      expect(
        fence.evaluate(
          point: office,
          accuracyMetres: 12,
          fixTime: now,
          now: now,
          isMocked: true,
        ),
        CheckInResult.mockedLocation,
      );
      expect(
        fence.evaluate(
          point: office,
          accuracyMetres: 12,
          fixTime: now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        CheckInResult.staleFix,
      );
      expect(
        fence.evaluate(
          point: office,
          accuracyMetres: 200,
          fixTime: now,
          now: now,
        ),
        CheckInResult.weakSignal,
      );
    });
  });

  group('AttendancePolicy', () {
    const policy = AttendancePolicy(); // 8:00 start, 10 min grace, absent 10:00

    test('check-in at 8:10 is present, 8:11 is late', () {
      expect(policy.statusFor(checkInMinutes: 490, nowMinutes: 490),
          AttendanceStatus.present);
      expect(policy.statusFor(checkInMinutes: 491, nowMinutes: 491),
          AttendanceStatus.late);
    });

    test('no check-in becomes absent only after the deadline', () {
      expect(policy.statusFor(nowMinutes: 599), isNull);
      expect(policy.statusFor(nowMinutes: 600), AttendanceStatus.absent);
    });

    test('approved leave wins over everything', () {
      expect(
        policy.statusFor(nowMinutes: 700, onApprovedLeave: true),
        AttendanceStatus.onLeave,
      );
    });
  });

  group('SalaryDeduction', () {
    const deduction = SalaryDeduction(monthlySalary: 50000, workingDays: 25);

    test('one day salary is salary / working days', () {
      expect(deduction.perDaySalary, 2000);
    });

    test('paid leave absorbs the first absence', () {
      expect(deduction.absentDeduction(1), 0);
      expect(deduction.absentDeduction(3), 4000);
    });

    test('late fine starts after the free allowance', () {
      expect(deduction.lateDeduction(2), 0);
      expect(deduction.lateDeduction(5), 360);
    });

    test('net salary combines both', () {
      expect(deduction.netSalary(absentDays: 3, lateCount: 5), 45640);
    });
  });
}
