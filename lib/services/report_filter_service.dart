import 'package:hive_flutter/hive_flutter.dart';

import '../models/date_range.dart';

/// ذخیره و بازیابی آخرین بازه‌ی فیلتر گزارش انتخاب‌شده توسط کاربر.
/// از یک باکس مستقل و بدون آداپتور استفاده می‌کند تا به داده‌های موجود دست نزند.
class ReportFilterService {
  /// نام باکس تنظیمات فیلتر گزارش.
  static const String _boxName = 'report_prefs';

  /// باکس باز شده؛ باید قبل از استفاده [init] صدا زده شود.
  static Box? _box;

  /// باکس را باز می‌کند؛ اگر قبلاً باز شده باشد کاری نمی‌کند.
  static Future<void> init() async {
    _box = Hive.isBoxOpen(_boxName) ? Hive.box(_boxName) : await Hive.openBox(_boxName);
  }

  /// آخرین بازه‌ی ذخیره‌شده؛ اگر چیزی ذخیره نشده یا خراب است null برمی‌گرداند.
  static DateRange? load() {
    final b = _box;
    if (b == null) return null;
    final from = b.get('from');
    final to = b.get('to');
    if (from == null || to == null) return null;
    return DateRange.fromJson({'from': from, 'to': to});
  }

  /// بازه را ذخیره می‌کند؛ خطای ذخیره باعث کرش برنامه نمی‌شود.
  static void save(DateRange range) {
    try {
      _box?.putAll(range.toJson());
    } catch (_) {
      // ذخیره‌ی ترجیحات کاربر حیاتی نیست؛ در صورت خطا نادیده گرفته می‌شود.
    }
  }
}
