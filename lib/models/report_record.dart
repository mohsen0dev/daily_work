// D:/flutter_project/daily_work/lib/models/report_record.dart
import 'work_type.dart';

/// یک کلاس برای یکپارچه‌سازی رکورد کارهای انجام شده و دریافتی‌ها برای گزارش‌گیری.
class ReportRecord {
  /// نوع رکورد: 'کارکرد' یا 'دریافتی'.
  final String type;

  /// نام کارفرما.
  final String employerName;

  /// تاریخ جلالی رکورد.
  final String jalaliDate;

  /// مبلغ مرتبط با رکورد (دستمزد برای کارکرد، مبلغ دریافتی برای دریافتی).
  final int amount;

  /// ساعات کار (فقط برای 'کارکرد'، در غیر این صورت null).
  final double? hours;

  /// نوع شیفت (فقط برای 'کارکرد').
  final WorkType? workType;

  /// ساعت اضافه‌کار (فقط برای 'کارکرد').
  final double overtimeHours;

  /// مبلغ اضافه‌کار (فقط برای 'کارکرد').
  final int overtimeWage;

  /// توضیحات/یادداشت مربوط به رکورد.
  final String description;

  /// سازنده ReportRecord.
  ReportRecord({
    required this.type,
    required this.employerName,
    required this.jalaliDate,
    required this.amount,
    this.hours,
    this.workType,
    this.overtimeHours = 0,
    this.overtimeWage = 0,
    this.description = '',
  });

  /// برچسب نوع شیفت برای جدول و PDF (جایگزین مقایسه‌های دوحالتی روی `hours`).
  String get shiftLabel {
    if (type != 'کارکرد') return '-';
    return workType?.label ?? 'یک روز';
  }

  /// متن ستون اضافه‌کار برای جدول و PDF.
  String get overtimeLabel {
    if (type != 'کارکرد' || overtimeHours <= 0) return '-';
    final h = overtimeHours == overtimeHours.roundToDouble()
        ? overtimeHours.toInt().toString()
        : overtimeHours.toStringAsFixed(1);
    return '$h ساعت';
  }

  bool get hasOvertime => type == 'کارکرد' && overtimeHours > 0;
}
