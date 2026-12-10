import 'package:hive/hive.dart';

import 'work_type.dart';

part 'work_day.g.dart';

@HiveType(typeId: 2)
class WorkDayModel extends HiveObject {
  @HiveField(5)
  int? wage; // مبلغ نهایی روز = مبلغ شیفت + مبلغ اضافه‌کار

  // Store Jalali date as yyyy/MM/dd for Persian date persistence
  @HiveField(0)
  String jalaliDate;

  @HiveField(1)
  int? employerId; // Hive key of Employer box

  @HiveField(2)
  bool worked; // true if worked this day

  @HiveField(3)
  double hours; // فقط برای سازگاری با داده‌های قدیمی؛ مرجع تشخیص شیفت نیست

  @HiveField(4)
  String? description;

  /// نوع شیفت: 'full' / 'half' / 'night'. برای داده‌های قدیمی null است و از
  /// [hours] خوانده می‌شود.
  @HiveField(6)
  String? workType;

  /// ساعت اضافه‌کار (nullable؛ اگر null باشد یعنی اضافه‌کار ثبت نشده).
  @HiveField(7)
  double? overtimeHours;

  /// مبلغ اضافه‌کار (قابل ویرایش توسط کاربر).
  @HiveField(8)
  int? overtimeWage;

  /// مبلغ خود شیفت (بدون اضافه‌کار) تا تفکیک «پایه / اضافه‌کار» در گزارش ممکن باشد.
  @HiveField(9)
  int? shiftWage;

  WorkDayModel({
    required this.jalaliDate,
    this.employerId,
    this.worked = false,
    this.hours = 0,
    this.description,
    this.wage,
    this.workType,
    this.overtimeHours,
    this.overtimeWage,
    this.shiftWage,
  });

  /// نوع شیفت این روز (با سازگاری عقب‌رو برای رکوردهای بدون `workType`).
  WorkType get type => WorkType.fromKey(workType, legacyHours: hours);

  bool get hasOvertime => (overtimeHours ?? 0) > 0 || (overtimeWage ?? 0) > 0;

  /// مبلغ شیفت؛ اگر ذخیره نشده باشد از مبلغ نهایی کسر اضافه‌کار محاسبه می‌شود.
  int get resolvedShiftWage => shiftWage ?? ((wage ?? 0) - (overtimeWage ?? 0));

  int get resolvedOvertimeWage => overtimeWage ?? 0;

  /// تبدیل مدل روز کاری به نقشه JSON برای پشتیبان‌گیری
  Map<String, dynamic> toJson() => {
    'wage': wage,
    'jalaliDate': jalaliDate,
    'employerId': employerId,
    'worked': worked,
    'hours': hours,
    'description': description,
    'workType': workType,
    'overtimeHours': overtimeHours,
    'overtimeWage': overtimeWage,
    'shiftWage': shiftWage,
  };

  /// ساخت مدل از نقشه JSON فایل پشتیبان (فیلدهای جدید اختیاری‌اند).
  factory WorkDayModel.fromJson(Map<String, dynamic> json) {
    final hours = (json['hours'] as num?)?.toDouble() ?? 0.0;
    return WorkDayModel(
      jalaliDate: (json['jalaliDate'] ?? '').toString(),
      employerId: json['employerId'] as int?,
      worked: json['worked'] == true,
      hours: hours,
      description: json['description'] as String?,
      wage: (json['wage'] as num?)?.toInt(),
      workType: json['workType'] as String?,
      overtimeHours: (json['overtimeHours'] as num?)?.toDouble(),
      overtimeWage: (json['overtimeWage'] as num?)?.toInt(),
      shiftWage: (json['shiftWage'] as num?)?.toInt(),
    );
  }
}
