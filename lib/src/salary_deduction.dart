/// Automatic salary deduction rules, the way small offices and businesses in
/// Pakistan commonly run them:
///
/// * One absent day (beyond paid leave) cuts one day's salary:
///   `monthlySalary / workingDaysInMonth`.
/// * A paid-leave day cuts nothing.
/// * Each late arrival beyond the free allowance cuts a fixed fine.
class SalaryDeduction {
  /// Fixed monthly salary.
  final double monthlySalary;

  /// Working days in the month being paid (for example 25 or 27).
  final int workingDays;

  /// Fine for each late arrival beyond [freeLatesPerMonth].
  final double lateFine;

  /// Late arrivals allowed per month before fines start.
  final int freeLatesPerMonth;

  /// Paid leave days available in the month.
  final int paidLeaveDays;

  const SalaryDeduction({
    required this.monthlySalary,
    required this.workingDays,
    this.lateFine = 120,
    this.freeLatesPerMonth = 2,
    this.paidLeaveDays = 1,
  });

  /// Salary for a single working day.
  double get perDaySalary => workingDays == 0 ? 0 : monthlySalary / workingDays;

  /// Deduction for [absentDays] in the month. Paid leave absorbs the first
  /// [paidLeaveDays] absences.
  double absentDeduction(int absentDays) {
    final chargeable = absentDays - paidLeaveDays;
    if (chargeable <= 0) return 0;
    return chargeable * perDaySalary;
  }

  /// Deduction for [lateCount] late arrivals in the month.
  double lateDeduction(int lateCount) {
    final chargeable = lateCount - freeLatesPerMonth;
    if (chargeable <= 0) return 0;
    return chargeable * lateFine;
  }

  /// Total deduction for the month.
  double totalDeduction({required int absentDays, required int lateCount}) =>
      absentDeduction(absentDays) + lateDeduction(lateCount);

  /// Salary actually payable after deductions.
  double netSalary({required int absentDays, required int lateCount}) =>
      monthlySalary -
      totalDeduction(absentDays: absentDays, lateCount: lateCount);
}
