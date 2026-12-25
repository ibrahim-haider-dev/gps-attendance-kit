/// Attendance status for one employee on one day.
enum AttendanceStatus { present, late, absent, onLeave }

/// Working-hours rules: when the day starts, how much grace is allowed, and
/// after what time a missing check-in becomes an absence.
///
/// Times are minutes since midnight so the policy is timezone-free; convert
/// your local clock time with [AttendancePolicy.minutesOf].
class AttendancePolicy {
  /// Official start, minutes since midnight. 8:00 AM = 480.
  final int startMinutes;

  /// Grace period after [startMinutes] before a check-in counts as late.
  final int graceMinutes;

  /// Earliest allowed check-in. 7:30 AM = 450. Earlier taps are ignored so
  /// nobody checks in at midnight for the next day.
  final int earliestCheckInMinutes;

  /// After this time a missing check-in is marked absent automatically.
  /// 10:00 AM = 600.
  final int absentAfterMinutes;

  const AttendancePolicy({
    this.startMinutes = 480,
    this.graceMinutes = 10,
    this.earliestCheckInMinutes = 450,
    this.absentAfterMinutes = 600,
  });

  /// Minutes since midnight for a local [DateTime].
  static int minutesOf(DateTime time) => time.hour * 60 + time.minute;

  /// True when a check-in at [minutes] is inside the allowed window.
  bool isCheckInWindowOpen(int minutes) => minutes >= earliestCheckInMinutes;

  /// Status for a check-in at [checkInMinutes], or `null` when there is no
  /// check-in yet and the absent deadline has not passed.
  AttendanceStatus? statusFor({
    int? checkInMinutes,
    required int nowMinutes,
    bool onApprovedLeave = false,
  }) {
    if (onApprovedLeave) return AttendanceStatus.onLeave;
    if (checkInMinutes == null) {
      return nowMinutes >= absentAfterMinutes
          ? AttendanceStatus.absent
          : null;
    }
    return checkInMinutes <= startMinutes + graceMinutes
        ? AttendanceStatus.present
        : AttendanceStatus.late;
  }
}
