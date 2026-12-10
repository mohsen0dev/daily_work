import '../models/settings.dart';
import '../models/work_type.dart';

/// تفکیک دستمزد یک روز کاری: مبلغ شیفت و مبلغ اضافه‌کار.
class WageBreakdown {
  const WageBreakdown({
    required this.type,
    required this.shiftWage,
    required this.overtimeHours,
    required this.overtimeRate,
    required this.overtimeWage,
  });

  final WorkType type;
  final int shiftWage;
  final double overtimeHours;
  final int overtimeRate;
  final int overtimeWage;

  int get total => shiftWage + overtimeWage;

  bool get hasOvertime => overtimeHours > 0 || overtimeWage > 0;
}

/// محاسبه دستمزد بر اساس نرخ‌های مستقل تنظیمات (بدون ضریب پنهان).
class WageCalculator {
  const WageCalculator._();

  /// مبلغ شیفت بر اساس نوع آن.
  static int shiftWageFor(SettingsModel settings, WorkType type) => settings.wageFor(type);

  /// مبلغ اضافه‌کار = ساعت × نرخ ساعتی اضافه‌کار.
  static int overtimeWageFor(SettingsModel settings, double hours) {
    if (hours <= 0) return 0;
    return (hours * settings.resolvedOvertimeHourlyRate).round();
  }

  /// محاسبه کامل با امکان بازنویسی دستی مبالغ (کاربر می‌تواند مبلغ را ویرایش کند).
  static WageBreakdown compute({
    required SettingsModel settings,
    required WorkType type,
    double overtimeHours = 0,
    int? shiftWageOverride,
    int? overtimeWageOverride,
  }) {
    final shift = shiftWageOverride ?? shiftWageFor(settings, type);
    final hourlyRate = settings.resolvedOvertimeHourlyRate;
    final overtime =
        overtimeWageOverride ??
        (overtimeHours > 0 ? (overtimeHours * hourlyRate).round() : 0);
    return WageBreakdown(
      type: type,
      shiftWage: shift,
      overtimeHours: overtimeHours,
      overtimeRate: hourlyRate,
      overtimeWage: overtime,
    );
  }
}
