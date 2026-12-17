import 'package:daily_work/controllers/setting_controller.dart';
import 'package:daily_work/utils/price_format.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

import '../controllers/payments_controller.dart';
import '../controllers/workdays_controller.dart';
import '../models/work_type.dart';
import '../utils/jalali_utils.dart';
import 'day_form_page.dart';

/// صفحه نمایش تقویم شمسی.
/// این صفحه روزهای کاری را با رنگ‌های مختلف نمایش می‌دهد و امکان انتخاب ماه و روز را فراهم می‌کند.
class CalendarPage extends StatefulWidget {
  /// سازنده CalendarPage.
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

/// State مربوط به ویجت CalendarPage.
class _CalendarPageState extends State<CalendarPage> {
  /// کنترلر روزهای کاری که از GetX دریافت می‌شود.
  final WorkDaysController workDaysController = Get.find<WorkDaysController>();
  final PaymentsController paymentsController = Get.find<PaymentsController>();
  final SettingsController settingCtrl = Get.find<SettingsController>();

  /// تاریخ جلالی فوکوس شده فعلی در تقویم.
  Jalali _focusedJalali = Jalali.now();

  /// روز انتخاب شده توسط کاربر در ماه فعلی.
  final RxInt _selectedDay = Jalali.now().day.obs;

  /// جهت انیمیشن جابه‌جایی ماه: 1 = ماه بعد (ورود از چپ)، -1 = ماه قبل (ورود از راست).
  int _slideDir = 1;

  // تابعی برای بارگذاری مجدد داده‌ها و بازسازی UI
  void _refreshCalendarData() {
    setState(() {
      _focusedJalali =
          _focusedJalali; // نیازی به تغییر نیست مگر اینکه بخواهیم ماه را عوض کنیم
      _selectedDay.value = _selectedDay.value; // حفظ روز انتخاب شده
    });
    // فراخوانی update برای اطمینان از اینکه کنترلر داده ها را دوباره بارگیری میکند
    workDaysController.update();
    // همچنین تنظیمات را نیز به روز رسانی میکنیم تا تم و سایر مقادیر اعمال شوند
    settingCtrl.update();
  }

  @override
  void initState() {
    super.initState();
    _refreshCalendarData(); // هنگام اولیه شدن صفحه، داده ها را بارگذاری میکنیم
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_focusedJalali.formatter.mN} ${_focusedJalali.year}'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            _refreshCalendarData(); // استفاده از تابع کمکی برای ریفرش
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _slideDir = -1; // ماه قبل: محتوا از سمت راست وارد شود
                _focusedJalali = _focusedJalali.addMonths(-1);
                _selectedDay.value = 1; // تنظیم روز به اول ماه هنگام تغییر ماه
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _slideDir = 1; // ماه بعد: محتوا از سمت چپ وارد شود
                _focusedJalali = _focusedJalali.addMonths(1);
                _selectedDay.value = 1; // تنظیم روز به اول ماه هنگام تغییر ماه
              });
            },
          ),
          // دکمه تنظیمات
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // انتقال به صفحه تنظیمات
              Get.toNamed('/settings')?.then((_) {
                _refreshCalendarData();
              });
            },
          ),
        ],
      ),
      // Use Obx to rebuild the widget when any Rx variable changes.
      body: SingleChildScrollView(
        child: Obx(() {
          final monthLength = _focusedJalali.monthLength;
          final firstWeekDay = Jalali(
            _focusedJalali.year,
            _focusedJalali.month,
            1,
          ).weekDay;
          final today = Jalali.now();
          final List<Widget> dayWidgets =
              []; // استفاده از const در صورت امکان برای محتویات

          // اضافه کردن فضاهای خالی برای روزهای اول هفته که در ماه قبل هستند
          for (int i = 1; i < firstWeekDay; i++) {
            dayWidgets.add(const SizedBox());
          }

          // اضافه کردن ویجت برای هر روز ماه
          for (int day = 1; day <= monthLength; day++) {
            final jd = Jalali(_focusedJalali.year, _focusedJalali.month, day);
            // دریافت اطلاعات روز کاری از کنترلر
            final wd = workDaysController.getByJalali(jd);
            final bool worked = wd?.worked == true;
            final bool isToday =
                (jd.year == today.year &&
                jd.month == today.month &&
                jd.day == today.day);
            final bool isSelected = day == _selectedDay.value;

            dayWidgets.add(
              GestureDetector(
                onTap: () async {
                  _selectedDay.value = day; // انتخاب روز
                  // ناوبری به صفحه فرم روز و انتظار برای نتیجه
                  await Get.to(() => DayFormPage(selectedDate: jd));
                  // پس از بازگشت از DayFormPage، داده ها را دوباره بارگذاری کن
                  _refreshCalendarData(); // به روز رسانی تقویم پس از تغییرات
                },
                child: _DayCell(
                  jd: jd,
                  worked: worked,
                  workType: wd?.type,
                  hasOvertime: wd?.hasOvertime ?? false,
                  overtimeHours: wd?.overtimeHours ?? 0,
                  isToday: isToday,
                  isPast:
                      jd.year * 10000 + jd.month * 100 + jd.day <
                      today.year * 10000 + today.month * 100 + today.day,
                  isSelected: isSelected,
                ),
              ),
            );
          }

          // فیلتر کردن روزهای کاری ماه جاری برای نمایش خلاصه
          final currentMonthWorkdays = workDaysController.workdays.values.where(
            (wd) {
              final workdayJalali = JalaliUtils.parseJalali(wd.jalaliDate);
              return workdayJalali.year == _focusedJalali.year &&
                  workdayJalali.month == _focusedJalali.month;
            },
          ).toList();

          // محاسبه تعداد روزهای کارکرد بر اساس نوع شیفت هر روز (یک روز / نیم‌روز / شب‌کار)
          final double workedDaysCount = currentMonthWorkdays
              .where((wd) => wd.worked)
              .fold<double>(0, (sum, wd) => sum + wd.type.dayValue);
          final String formattedWorkedDays = workedDaysCount % 1 == 0
              ? workedDaysCount.toInt().toString()
              : workedDaysCount.toStringAsFixed(1);

          final int fullDays = currentMonthWorkdays
              .where((wd) => wd.worked && wd.type == WorkType.full)
              .length;
          final int halfDays = currentMonthWorkdays
              .where((wd) => wd.worked && wd.type == WorkType.half)
              .length;
          final int nightDays = currentMonthWorkdays
              .where((wd) => wd.worked && wd.type == WorkType.night)
              .length;
          final double overtimeHours = currentMonthWorkdays.fold<double>(
            0,
            (sum, wd) => sum + (wd.overtimeHours ?? 0),
          );

          // محاسبه مجموع دستمزد ماه جاری
          final int totalWageForMonth = currentMonthWorkdays.fold<int>(
            0,
            (sum, wd) => sum + (wd.wage ?? 0),
          );
          final String formattedWage = totalWageForMonth.toPriceString();

          // فیلتر کردن پرداخت‌های ماه جاری
          final currentMonthPayments = paymentsController.payments.where((p) {
            final paymentJalali = JalaliUtils.parseJalali(
              p.value.jalaliDate,
            ); // p.value
            return paymentJalali.year == _focusedJalali.year &&
                paymentJalali.month == _focusedJalali.month;
          }).toList();

          // محاسبه مجموع دریافتی ماه جاری
          final int totalPaymentsForMonth = currentMonthPayments.fold<int>(
            0,
            (sum, p) => sum + p.value.amount,
          );
          final String formattedPayments = totalPaymentsForMonth
              .toPriceString();
          // مانده حساب: دستمزد منهای دریافتی
          final int monthBalance = totalWageForMonth - totalPaymentsForMonth;
          // ---------- پایان منطق محاسبات برای خلاصه ماه ----------

          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.all(8.0),
              child: ClipRect(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(
                    'calendar-${_focusedJalali.year}-${_focusedJalali.month}',
                  ),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) {
                    // کل محتوای تقویم مثل یک صفحه از بیرون کادر وارد می‌شود:
                    // ماه بعد از چپ، ماه قبل از راست (با عرض کامل محتوا).
                    final dx = (1 - t) * (_slideDir > 0 ? -1.0 : 1.0);
                    return FractionalTranslation(
                      translation: Offset(dx, 0),
                      child: child,
                    );
                  },
                  child: Column(
                  children: [
                    _weekdayHeader(),
                    const SizedBox(height: 8), // استفاده از const
                    GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 7,
                      shrinkWrap: true,
                      children: dayWidgets,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 12,
                        horizontal: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? WorkCalendarColors.darkSurface
                            : WorkCalendarColors.lightSurface,
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? WorkCalendarColors.darkAssetBorder
                              : WorkCalendarColors.lightAssetBorder,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SummaryTable(
                            headers: const [
                              'روزکار',
                              'نیم‌روز',
                              'شب‌کار',
                              'اضافه‌کاری',
                            ],
                            values: [
                              '$fullDays',
                              '$halfDays',
                              '$nightDays',
                              '${overtimeHours % 1 == 0 ? overtimeHours.toInt() : overtimeHours.toStringAsFixed(1)} ساعت',
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'مجموع روزهای کارکرد: $formattedWorkedDays روز',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          _SummaryTable(
                            headers: const [
                              'مجموع دستمزد',
                              'مجموع دریافتی',
                              'مانده حساب',
                            ],
                            values: [
                              formattedWage,
                              formattedPayments,
                              monthBalance > 0
                                  ? '+${monthBalance.toPriceString()}'
                                  : monthBalance < 0
                                  ? '-${(-monthBalance).toPriceString()}'
                                  : '0',
                            ],
                          ),
                          const SizedBox(height: 6),
                          BalanceNote(
                            wage: totalWageForMonth,
                            paid: totalPaymentsForMonth,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _CalendarLegend(),
                  ],
                ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// سربرگ روزهای هفته؛ جمعه قرمز، بقیه با رنگ ملایم هماهنگ با تم.
  Widget _weekdayHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekdayStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: isDark
          ? WorkCalendarColors.darkMutedText
          : WorkCalendarColors.lightMutedText,
    );
    const fridayStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: Color(0xFFEF4444),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Text('ش', style: weekdayStyle),
        Text('ی', style: weekdayStyle),
        Text('د', style: weekdayStyle),
        Text('س', style: weekdayStyle),
        Text('چ', style: weekdayStyle),
        Text('پ', style: weekdayStyle),
        const Text('ج', style: fridayStyle),
      ],
    );
  }
}

/// جدول کوچک خلاصه: ردیف اول سرستون‌ها و ردیف دوم مقادیر.
class _SummaryTable extends StatelessWidget {
  const _SummaryTable({required this.headers, required this.values});

  final List<String> headers;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? WorkCalendarColors.darkAssetBorder
        : WorkCalendarColors.lightAssetBorder;
    final headerColor = isDark
        ? WorkCalendarColors.darkMutedText
        : WorkCalendarColors.lightMutedText;
    final valueColor = Theme.of(context).textTheme.bodyMedium!.color!;

    return Table(
      border: TableBorder(
        top: BorderSide(color: borderColor),
        bottom: BorderSide(color: borderColor),
        horizontalInside: BorderSide(color: borderColor),
        verticalInside: BorderSide(color: borderColor),
      ),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            for (final h in headers)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Text(
                  h,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: headerColor,
                  ),
                ),
              ),
          ],
        ),
        TableRow(
          children: [
            for (final v in values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Text(
                  v,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// متن توضیحی «مانده حساب» در خلاصه‌ی ماه متناسب با وضعیت:
/// بدهی کارفرما، دریافت بیشتر از دستمزد، یا تسویه‌ی کامل.
class BalanceNote extends StatelessWidget {
  const BalanceNote({super.key, required this.wage, required this.paid});

  final int wage;
  final int paid;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int diff = wage - paid;
    final String amountText = diff.abs().toPriceString();
    final String explanation;
    final Color accent;

    if (diff > 0) {
      explanation = 'کارفرما $amountText تومان به شما بدهکار است.';
      accent = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);
    } else if (diff < 0) {
      explanation = '$amountText تومان بیشتر از دستمزدتان دریافت کرده‌اید.';
      accent = isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8);
    } else {
      explanation = 'دریافتی و دستمزد برابر است؛ حساب تسویه است.';
      accent = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        explanation,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: accent,
        ),
      ),
    );
  }
}

/// راهنمای رنگ پس‌زمینه سلول‌های تقویم؛ رنگ‌ها با تم روشن/تاریک هماهنگ می‌شوند.
class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final mutedText = isDark
        ? WorkCalendarColors.darkMutedText
        : WorkCalendarColors.lightMutedText;
    final assetBorder = isDark
        ? WorkCalendarColors.darkAssetBorder
        : WorkCalendarColors.lightAssetBorder;
    final surfaceColor = isDark
        ? WorkCalendarColors.darkSurface
        : WorkCalendarColors.lightSurface;
    final items = <(String, Color, IconData?)>[
      (
        'روز کامل',
        isDark
            ? WorkCalendarColors.darkFullDayBg
            : WorkCalendarColors.lightFullDayBg,
        null,
      ),
      (
        'نیم‌روز',
        isDark
            ? WorkCalendarColors.darkHalfDayBg
            : WorkCalendarColors.lightHalfDayBg,
        Icons.brightness_6,
      ),
      (
        'شب‌کاری',
        isDark
            ? WorkCalendarColors.darkNightShiftBg
            : WorkCalendarColors.lightNightShiftBg,
        Icons.nightlight_round,
      ),
      (
        'تعطیل',
        isDark
            ? WorkCalendarColors.darkIdlePastBg
            : WorkCalendarColors.lightIdlePastBg,
        Icons.event_busy,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border.all(color: assetBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('راهنمای رنگ تقویم', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final item in items)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: item.$2,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: assetBorder, width: 0.7),
                      ),
                      child: item.$3 == null
                          ? null
                          : Icon(item.$3, size: 11, color: mutedText),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.$1,
                      style: TextStyle(fontSize: 12, color: mutedText),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// توکن‌های رنگی تقویم برای تم روشن و تاریک.
/// هر خانواده (شیفت، تعطیل، آینده، جمعه) سه رنگ جدا دارد: پس‌زمینه، متن و حاشیه؛
/// متن هر خانه روی پس‌زمینه‌ی خودش کنتراست خوانا (>= 4.5:1) دارد.
class WorkCalendarColors {
  // ---------- Light Theme ----------
  static const lightFutureBg = Color(0xFFFFFFFF);
  static const lightFutureText = Color(0xFF64748B);
  static const lightFutureBorder = Color(0xFFE2E8F0);

  static const lightIdlePastBg = Color(0xFFEEF2F7);
  static const lightIdlePastText = Color(0xFF475569);
  static const lightIdlePastBorder = Color(0xFFCBD5E1);

  static const lightFullDayBg = Color(0xFFD1FAE5);
  static const lightFullDayText = Color(0xFF065F46);
  static const lightFullDayBorder = Color(0xFF34D399);

  static const lightHalfDayBg = Color(0xFFDBEAFE);
  static const lightHalfDayText = Color(0xFF1E40AF);
  static const lightHalfDayBorder = Color(0xFF60A5FA);

  static const lightNightShiftBg = Color(0xFFEDE9FE);
  static const lightNightShiftText = Color(0xFF4C1D95);
  static const lightNightShiftBorder = Color(0xFF8B5CF6);

  static const lightFridayBg = Color(0xFFFEF2F2);
  static const lightFridayText = Color(0xFFB91C1C);
  static const lightFridayBorder = Color(0xFFFCA5A5);

  static const lightFridayPastBg = Color(0xFFFEE2E2);
  static const lightFridayPastText = Color(0xFF991B1B);
  static const lightFridayPastBorder = Color(0xFFF87171);

  static const lightTodayRing = Color(0xFF2563EB);
  static const lightSelectedRing = Color(0xFF60A5FA);
  static const lightSurface = Color(0xFFF8FAFC);
  static const lightAssetBorder = Color(0xFFE4ECFC);
  static const lightMutedText = Color(0xFF475569);
  static const lightOvertimeBg = Color(0xFFC2410C);
  static const lightOvertimeText = Color(0xFFFFFFFF);

  // ---------- Dark Theme ----------
  static const darkFutureBg = Color(0xFF1B1F27);
  static const darkFutureText = Color(0xFF94A3B8);
  static const darkFutureBorder = Color(0xFF2A3140);

  static const darkIdlePastBg = Color(0xFF262B35);
  static const darkIdlePastText = Color(0xFFA8B3C4);
  static const darkIdlePastBorder = Color(0xFF343C4A);

  static const darkFullDayBg = Color(0xFF123D33);
  static const darkFullDayText = Color(0xFFA7F3D0);
  static const darkFullDayBorder = Color(0xFF10B981);

  static const darkHalfDayBg = Color(0xFF1E3A5F);
  static const darkHalfDayText = Color(0xFFBFDBFE);
  static const darkHalfDayBorder = Color(0xFF3B82F6);

  static const darkNightShiftBg = Color(0xFF2E1A4A);
  static const darkNightShiftText = Color(0xFFDDD6FE);
  static const darkNightShiftBorder = Color(0xFF7C3AED);

  static const darkFridayBg = Color(0xFF2A1D22);
  static const darkFridayText = Color(0xFFFCA5A5);
  static const darkFridayBorder = Color(0xFF7F1D1D);

  static const darkFridayPastBg = Color(0xFF3F1D24);
  static const darkFridayPastText = Color(0xFFFECACA);
  static const darkFridayPastBorder = Color(0xFFEF4444);

  static const darkTodayRing = Color(0xFF5EEAD4);
  static const darkSelectedRing = Color(0xFF5EEAD4);
  static const darkSurface = Color(0xFF192134);
  static const darkAssetBorder = Color(0xFF2A3140);
  static const darkMutedText = Color(0xFF94A3B8);
  static const darkOvertimeBg = Color(0xFFFDBA74);
  static const darkOvertimeText = Color(0xFF431407);
}

/// رنگ‌های یک خانه‌ی تقویم: پس‌زمینه، متن و حاشیه.
typedef _CellPalette = ({Color bg, Color text, Color border});

/// ویجت نمایش دهنده یک سلول (روز) در تقویم.
class _DayCell extends StatelessWidget {
  /// تاریخ جلالی مربوط به این سلول.
  final Jalali jd;

  /// وضعیت کار شده بودن روز (آیا کار در این روز ثبت شده است).
  final bool worked;

  /// نوع شیفت این روز (برای رنگ سلول).
  final WorkType? workType;

  /// آیا این روز اضافه‌کار دارد.
  final bool hasOvertime;

  /// تعداد ساعت اضافه‌کار این روز (برای نمایش «+۲ ساعت»).
  final double overtimeHours;

  /// آیا این روز، روز جاری است.
  final bool isToday;

  /// آیا این روز، روز انتخاب شده توسط کاربر است.
  final bool isSelected;

  /// آیا این روز قبل از امروز است (برای تفکیک روزهای تعطیل گذشته از آینده).
  final bool isPast;

  /// سازنده _DayCell.
  const _DayCell({
    required this.jd,
    required this.worked,
    this.workType,
    this.hasOvertime = false,
    this.overtimeHours = 0,
    required this.isToday,
    this.isPast = false,
    this.isSelected = false,
  });

  /// پالت خانه بر اساس نوع شیفت، جمعه بودن، گذشته/آینده و تم روشن/تاریک.
  /// شیفت‌ها از هم به‌وضوح قابل تفکیک‌اند:
  /// روز کامل = سبز زمردی، نیم‌روز = آبی آسمانی، شب‌کاری = بنفش.
  /// روزِ تعطیل گذشته = خاکستری پررنگ‌تر؛ روز آینده = سطح خیلی روشن/تیره؛ جمعه‌ها قرمز.
  _CellPalette _cellPalette(bool isDark, bool isFriday, bool isPast) {
    if (!worked) {
      if (isFriday) {
        if (isPast) {
          return isDark
              ? (
                  bg: WorkCalendarColors.darkFridayPastBg,
                  text: WorkCalendarColors.darkFridayPastText,
                  border: WorkCalendarColors.darkFridayPastBorder,
                )
              : (
                  bg: WorkCalendarColors.lightFridayPastBg,
                  text: WorkCalendarColors.lightFridayPastText,
                  border: WorkCalendarColors.lightFridayPastBorder,
                );
        }
        return isDark
            ? (
                bg: WorkCalendarColors.darkFridayBg,
                text: WorkCalendarColors.darkFridayText,
                border: WorkCalendarColors.darkFridayBorder,
              )
            : (
                bg: WorkCalendarColors.lightFridayBg,
                text: WorkCalendarColors.lightFridayText,
                border: WorkCalendarColors.lightFridayBorder,
              );
      }
      if (isPast) {
        return isDark
            ? (
                bg: WorkCalendarColors.darkIdlePastBg,
                text: WorkCalendarColors.darkIdlePastText,
                border: WorkCalendarColors.darkIdlePastBorder,
              )
            : (
                bg: WorkCalendarColors.lightIdlePastBg,
                text: WorkCalendarColors.lightIdlePastText,
                border: WorkCalendarColors.lightIdlePastBorder,
              );
      }
      return isDark
          ? (
              bg: WorkCalendarColors.darkFutureBg,
              text: WorkCalendarColors.darkFutureText,
              border: WorkCalendarColors.darkFutureBorder,
            )
          : (
              bg: WorkCalendarColors.lightFutureBg,
              text: WorkCalendarColors.lightFutureText,
              border: WorkCalendarColors.lightFutureBorder,
            );
    }
    switch (workType ?? WorkType.full) {
      case WorkType.full:
        return isDark
            ? (
                bg: WorkCalendarColors.darkFullDayBg,
                text: WorkCalendarColors.darkFullDayText,
                border: WorkCalendarColors.darkFullDayBorder,
              )
            : (
                bg: WorkCalendarColors.lightFullDayBg,
                text: WorkCalendarColors.lightFullDayText,
                border: WorkCalendarColors.lightFullDayBorder,
              );
      case WorkType.half:
        return isDark
            ? (
                bg: WorkCalendarColors.darkHalfDayBg,
                text: WorkCalendarColors.darkHalfDayText,
                border: WorkCalendarColors.darkHalfDayBorder,
              )
            : (
                bg: WorkCalendarColors.lightHalfDayBg,
                text: WorkCalendarColors.lightHalfDayText,
                border: WorkCalendarColors.lightHalfDayBorder,
              );
      case WorkType.night:
        return isDark
            ? (
                bg: WorkCalendarColors.darkNightShiftBg,
                text: WorkCalendarColors.darkNightShiftText,
                border: WorkCalendarColors.darkNightShiftBorder,
              )
            : (
                bg: WorkCalendarColors.lightNightShiftBg,
                text: WorkCalendarColors.lightNightShiftText,
                border: WorkCalendarColors.lightNightShiftBorder,
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isFriday = jd.weekDay == 7;
    final bool isDark = theme.brightness == Brightness.dark;
    final palette = _cellPalette(isDark, isFriday, isPast);

    final todayRing = isDark
        ? WorkCalendarColors.darkTodayRing
        : WorkCalendarColors.lightTodayRing;
    final selectedRing = isDark
        ? WorkCalendarColors.darkSelectedRing
        : WorkCalendarColors.lightSelectedRing;

    final Color borderColor = isToday
        ? todayRing
        : isSelected
        ? selectedRing
        : palette.border;
    final double borderWidth = isToday
        ? 2
        : isSelected
        ? 1.6
        : 1;

    final overtimeBg = isDark
        ? WorkCalendarColors.darkOvertimeBg
        : WorkCalendarColors.lightOvertimeBg;
    final overtimeText = isDark
        ? WorkCalendarColors.darkOvertimeText
        : WorkCalendarColors.lightOvertimeText;

    return Container(
      margin: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          Center(
            child: Text(
              '${jd.day}',
              style: TextStyle(
                fontWeight: isToday ? FontWeight.w800 : FontWeight.bold,
                color: isToday && !worked && !isFriday
                    ? theme.colorScheme.primary
                    : palette.text,
                fontSize: worked ? 16 : 14,
              ),
            ),
          ),
          if (!worked && isPast)
            Positioned(
              top: 3,
              left: 3,
              child: Icon(
                Icons.event_busy,
                size: 11,
                color: palette.text.withValues(alpha: 0.75),
              ),
            ),
          if (worked &&
              (workType == WorkType.night || workType == WorkType.half))
            Positioned(
              top: 3,
              left: 3,
              child: Icon(
                workType == WorkType.night
                    ? Icons.nightlight_round
                    : Icons.brightness_5,
                size: 11,
                color: palette.text,
              ),
            ),
          if (hasOvertime)
            Positioned(
              bottom: 2,
              child: Container(
                key: ValueKey('overtime-badge-${jd.day}'),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: overtimeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${overtimeHours % 1 == 0 ? overtimeHours.toInt() : overtimeHours.toStringAsFixed(1)} ساعت',
                  style: TextStyle(
                    color: overtimeText,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
