import 'package:persian_datetime_picker/persian_datetime_picker.dart' as sh;

import '../utils/jalali_utils.dart';

/// بازه‌ی تاریخ شمسی (شامل حد پایین و بالا) برای فیلتر گزارش‌ها.
class DateRange {
  /// تاریخ شروع بازه (شامل خود روز).
  final sh.Jalali from;

  /// تاریخ پایان بازه (شامل خود روز).
  final sh.Jalali to;

  /// سازنده بازه؛ اگر ترتیب از/تا برعکس باشد خودکار مرتب می‌شود.
  DateRange(sh.Jalali a, sh.Jalali b)
      : from = a.compareTo(b) <= 0 ? a : b,
        to = a.compareTo(b) <= 0 ? b : a;

  /// بازه‌ی کل ماه جلالی داده‌شده (اول تا آخر ماه).
  factory DateRange.wholeMonth(sh.Jalali monthStart) {
    return DateRange(monthStart, sh.Jalali(monthStart.year, monthStart.month, monthStart.monthLength));
  }

  /// بازه‌ی ماه جاری.
  factory DateRange.currentMonth() {
    final now = sh.Jalali.now();
    return DateRange.wholeMonth(sh.Jalali(now.year, now.month, 1));
  }

  /// بررسی می‌کند آیا رشته‌ی تاریخ جلالی داخل بازه است یا نه.
  /// تاریخ خراب باعث کرش نمی‌شود و به‌عنوان خارج از بازه در نظر گرفته می‌شود.
  bool contains(String jalaliDate) {
    try {
      final v = _toInt(JalaliUtils.parseJalali(jalaliDate));
      return v >= _toInt(from) && v <= _toInt(to);
    } on FormatException {
      return false;
    }
  }

  /// برچسب فارسی بازه برای نمایش در UI.
  String get label {
    final sameMonth = from.year == to.year && from.month == to.month;
    if (sameMonth && from.day == 1 && to.day == to.monthLength) {
      return 'کل ${from.formatter.mN} ${from.year}';
    }
    if (sameMonth) {
      return '${_fa(from.day)} تا ${_fa(to.day)} ${from.formatter.mN} ${from.year}';
    }
    return '${from.day} ${from.formatter.mN} تا ${to.day} ${to.formatter.mN} ${to.year}';
  }

  static int _toInt(sh.Jalali j) => j.year * 10000 + j.month * 100 + j.day;

  static String _fa(int n) => n.toString().replaceAllMapped(
        RegExp(r'\d'),
        (m) => ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'][int.parse(m.group(1)!)],
      );

  /// سری‌سازی برای ذخیره‌ی آخرین بازه‌ی انتخابی کاربر.
  Map<String, String> toJson() => {
        'from': JalaliUtils.formatFromJalali(from),
        'to': JalaliUtils.formatFromJalali(to),
      };

  /// بازسازی از داده‌ی ذخیره‌شده؛ داده‌ی خراب باعث کرش نمی‌شود.
  static DateRange? fromJson(Map<dynamic, dynamic> json) {
    try {
      final f = (json['from'] ?? '').toString();
      final t = (json['to'] ?? '').toString();
      if (f.isEmpty || t.isEmpty) return null;
      return DateRange(JalaliUtils.parseJalali(f), JalaliUtils.parseJalali(t));
    } on FormatException {
      return null;
    }
  }
}
