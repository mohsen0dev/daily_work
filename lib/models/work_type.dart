/// نوع شیفت کاری یک روز. مرجع تشخیص نوع شیفت (جایگزین مقایسه‌های ضمنی روی `hours`).
enum WorkType {
  full,
  half,
  night;

  /// کلید ذخیره‌سازی در Hive و فایل پشتیبان.
  String get key => name;

  /// برچسب فارسی برای نمایش در فرم، تقویم و گزارش‌ها.
  String get label => switch (this) {
    WorkType.full => 'یک روز',
    WorkType.half => 'نیم‌روز',
    WorkType.night => 'شب‌کار',
  };

  /// مقدار این شیفت در «تعداد روز کاری» (برای موجودی و گزارش).
  double get dayValue => switch (this) {
    WorkType.full => 1.0,
    WorkType.half => 0.5,
    WorkType.night => 1.0,
  };

  /// خواندن نوع شیفت از کلید ذخیره‌شده؛ برای داده‌های قدیمی که فیلد را ندارند
  /// از [legacyHours] استفاده می‌شود (۴ ساعت = نیم‌روز، بقیه = یک روز).
  static WorkType fromKey(String? key, {double? legacyHours}) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return legacyHours != null && legacyHours == 4 ? WorkType.half : WorkType.full;
  }
}
