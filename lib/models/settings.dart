import 'package:hive/hive.dart';

import 'work_type.dart';

part 'settings.g.dart';

@HiveType(typeId: 4)
class SettingsModel extends HiveObject {
  @HiveField(0)
  bool isDaily; // true = daily wage, false = hourly

  @HiveField(1)
  int dailyWage; // if isDaily

  @HiveField(2)
  int hourlyWage; // if hourly

  @HiveField(3)
  bool isDarkMode;

  @HiveField(4) // فیلد جدید برای کارفرمای پیش‌فرض
  int? defaultEmployerId;

  /// نرخ مستقل شیفت شب؛ اگر null باشد از دستمزد روزانه استفاده می‌شود.
  @HiveField(5)
  int? nightWage;

  /// نرخ مستقل نیم‌روز؛ اگر null باشد نصف دستمزد روزانه است.
  @HiveField(6)
  int? halfDayWage;

  /// نرخ ساعتی اضافه‌کار.
  @HiveField(7)
  int? overtimeHourlyRate;

  /// ساعت استاندارد شیفت‌ها (برای محاسبه و نمایش).
  @HiveField(8)
  double? fullDayHours;

  @HiveField(9)
  double? halfDayHours;

  @HiveField(10)
  double? nightHours;

  SettingsModel({
    this.isDaily = true,
    this.dailyWage = 0,
    this.hourlyWage = 0,
    this.isDarkMode = false,
    this.defaultEmployerId,
    this.nightWage,
    this.halfDayWage,
    this.overtimeHourlyRate,
    this.fullDayHours,
    this.halfDayHours,
    this.nightHours,
  });

  /// نرخ این شیفت بر اساس تنظیمات جاری (با مقادیر پیش‌فرض منطقی).
  int wageFor(WorkType type) => switch (type) {
    WorkType.full => dailyWage,
    WorkType.half => halfDayWage ?? (dailyWage / 2).round(),
    WorkType.night => nightWage ?? dailyWage,
  };

  /// ساعت استاندارد این شیفت.
  double hoursFor(WorkType type) => switch (type) {
    WorkType.full => fullDayHours ?? 8,
    WorkType.half => halfDayHours ?? 4,
    WorkType.night => nightHours ?? 8,
  };

  /// نرخ ساعتی اضافه‌کار؛ پیش‌فرض: دستمزد روزانه تقسیم بر ساعت استاندارد روز.
  int get resolvedOvertimeHourlyRate =>
      overtimeHourlyRate ?? (dailyWage / (fullDayHours ?? 8)).round();

  SettingsModel copyWith({
    bool? isDaily,
    int? dailyWage,
    int? hourlyWage,
    int? defaultEmployerId,
    bool? isDarkMode,
    int? nightWage,
    int? halfDayWage,
    int? overtimeHourlyRate,
    double? fullDayHours,
    double? halfDayHours,
    double? nightHours,
  }) {
    return SettingsModel(
      isDaily: isDaily ?? this.isDaily,
      dailyWage: dailyWage ?? this.dailyWage,
      hourlyWage: hourlyWage ?? this.hourlyWage,
      defaultEmployerId: defaultEmployerId ?? this.defaultEmployerId,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      nightWage: nightWage ?? this.nightWage,
      halfDayWage: halfDayWage ?? this.halfDayWage,
      overtimeHourlyRate: overtimeHourlyRate ?? this.overtimeHourlyRate,
      fullDayHours: fullDayHours ?? this.fullDayHours,
      halfDayHours: halfDayHours ?? this.halfDayHours,
      nightHours: nightHours ?? this.nightHours,
    );
  }

  /// تبدیل مدل تنظیمات به نقشه JSON برای پشتیبان‌گیری
  Map<String, dynamic> toJson() => {
    'isDaily': isDaily,
    'dailyWage': dailyWage,
    'hourlyWage': hourlyWage,
    'isDarkMode': isDarkMode,
    'defaultEmployerId': defaultEmployerId,
    'nightWage': nightWage,
    'halfDayWage': halfDayWage,
    'overtimeHourlyRate': overtimeHourlyRate,
    'fullDayHours': fullDayHours,
    'halfDayHours': halfDayHours,
    'nightHours': nightHours,
  };

  /// ساخت مدل تنظیمات از نقشه JSON پشتیبان (فیلدهای جدید اختیاری‌اند).
  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
    isDaily: json['isDaily'] != false,
    dailyWage: (json['dailyWage'] as num?)?.toInt() ?? 0,
    hourlyWage: (json['hourlyWage'] as num?)?.toInt() ?? 0,
    isDarkMode: json['isDarkMode'] == true,
    defaultEmployerId: json['defaultEmployerId'] as int?,
    nightWage: (json['nightWage'] as num?)?.toInt(),
    halfDayWage: (json['halfDayWage'] as num?)?.toInt(),
    overtimeHourlyRate: (json['overtimeHourlyRate'] as num?)?.toInt(),
    fullDayHours: (json['fullDayHours'] as num?)?.toDouble(),
    halfDayHours: (json['halfDayHours'] as num?)?.toDouble(),
    nightHours: (json['nightHours'] as num?)?.toDouble(),
  );
}
