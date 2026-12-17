import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:daily_work/utils/jalali_utils.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart' as sh;

import '../controllers/setting_controller.dart';
import '../controllers/workdays_controller.dart';
import '../controllers/employers_controller.dart';
import '../models/settings.dart';
import '../models/work_day.dart';
import '../models/work_type.dart';
import '../services/wage_calculator.dart';
import '../utils/formater.dart';
import '../utils/price_format.dart';

class DayFormPage extends StatefulWidget {
  final sh.Jalali selectedDate;

  const DayFormPage({super.key, required this.selectedDate});

  @override
  State<DayFormPage> createState() => _DayFormPageState();
}

class _DayFormPageState extends State<DayFormPage> {
  final WorkDaysController workDaysController = Get.find<WorkDaysController>();
  final EmployersController employersController =
      Get.find<EmployersController>();
  final SettingsController settingCtrl = Get.find<SettingsController>();
  String? _employerErrorText;
  String? _wageErrorText;
  String? _overtimeHoursErrorText;
  String? _overtimeWageErrorText;
  late WorkDayModel? existingWorkDay;
  int? selectedEmployerId;
  bool worked = false;
  WorkType workType = WorkType.full;
  bool hasOvertime = false;

  /// اگر کاربر مبلغ اضافه‌کار را دستی عوض کرده باشد، دیگر خودکار بازنویسی نمی‌شود.
  bool _overtimeWageTouched = false;

  final TextEditingController wageTextController = TextEditingController();
  final TextEditingController overtimeHoursController = TextEditingController();
  final TextEditingController overtimeWageController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  SettingsModel get settings => settingCtrl.settings.value;

  @override
  void initState() {
    super.initState();
    existingWorkDay = workDaysController.getByJalali(widget.selectedDate);
    if (existingWorkDay != null) {
      selectedEmployerId = existingWorkDay!.employerId;
      worked = existingWorkDay!.worked;
      workType = existingWorkDay!.type;
      hasOvertime = existingWorkDay!.hasOvertime;
      if (existingWorkDay!.hasOvertime) {
        overtimeHoursController.text = _formatHours(
          existingWorkDay!.overtimeHours ?? 0,
        );
        overtimeWageController.text = (existingWorkDay!.resolvedOvertimeWage)
            .toPriceString();
        _overtimeWageTouched = existingWorkDay!.overtimeWage != null;
      }
      descriptionController.text = existingWorkDay!.description ?? '';
      final storedShift = existingWorkDay!.wage != null
          ? existingWorkDay!.resolvedShiftWage
          : null;
      wageTextController.text = (storedShift ?? settings.wageFor(workType))
          .toPriceString();
    } else {
      selectedEmployerId = settings.defaultEmployerId;
      final defaultWage = settings.wageFor(workType);
      wageTextController.text = defaultWage > 0
          ? defaultWage.toPriceString()
          : '';
    }
  }

  String _formatHours(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  int _parseNumber(String text) =>
      int.tryParse(text.replaceAll(',', '').replaceAll('٬', '').trim()) ?? 0;

  double _parseHours(String text) =>
      double.tryParse(text.replaceAll(',', '').trim().replaceAll('٫', '.')) ??
      0;

  /// وقتی نوع شیفت عوض می‌شود، مبلغ شیفت با نرخ همان شیفت از تنظیمات پر می‌شود.
  void _onWorkTypeChanged(WorkType type) {
    setState(() {
      workType = type;
      wageTextController.text = settings.wageFor(type).toPriceString();
      _wageErrorText = null;
      if (hasOvertime) {
        _syncOvertimeWage();
      }
    });
  }

  void _onOvertimeHoursChanged(String _) {
    if (!_overtimeWageTouched) {
      _syncOvertimeWage(notify: false);
    }
    setState(() {
      _overtimeHoursErrorText = null;
    });
  }

  void _syncOvertimeWage({bool notify = true}) {
    final hours = _parseHours(overtimeHoursController.text);
    final computed = WageCalculator.overtimeWageFor(settings, hours);
    overtimeWageController.text = computed.toPriceString();
    if (notify) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final jd = widget.selectedDate;

    return Scaffold(
      appBar: AppBar(
        title: Text('${jd.day}/${jd.month}/${jd.year}'),
        centerTitle: true,
        actions: [
          if (existingWorkDay != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _showDeleteConfirmDialog,
            ),
        ],
      ),
      floatingActionButton: SizedBox(
        width: MediaQuery.of(context).size.width / 1.3,
        height: 50,
        child: FilledButton(
          onPressed: _saveWorkDay,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(
            existingWorkDay != null ? 'بروزرسانی' : 'ذخیره',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Work Status
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 30),
                    child: child,
                  ),
                );
              },
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.work, color: Colors.blue, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'وضعیت کار',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('روز کاری'),
                        subtitle: Text(worked ? 'کار کردم' : 'کار نکردم'),
                        value: worked,
                        onChanged: (value) {
                          setState(() {
                            worked = value;
                          });
                        },
                        activeThumbColor: Colors.blue,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
            AnimatedSize(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              child: worked
                  ? Column(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 500),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 30),
                                child: child,
                              ),
                            );
                          },
                          child: Card(
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.person_search,
                                        color: Colors.blue,
                                        size: 22,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'انتخاب کارفرما',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<int?>(
                                    initialValue: selectedEmployerId,

                                    decoration: InputDecoration(
                                      labelText: 'انتخاب کارفرما',
                                      border: const OutlineInputBorder(),
                                      errorText: _employerErrorText,
                                    ),
                                    hint: const Text('کارفرما را انتخاب کنید'),
                                    items: employersController.employers.map((
                                      entry,
                                    ) {
                                      return DropdownMenuItem<int?>(
                                        value: entry.key,
                                        child: Text(entry.value.name),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedEmployerId = value;
                                        if (value != null) {
                                          _employerErrorText = null;
                                        }
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.schedule,
                                        color: Colors.purple,
                                        size: 22,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'نوع شیفت',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _ShiftTypeSelector(
                                    value: workType,
                                    onChanged: _onWorkTypeChanged,
                                    settings: settings,
                                  ),
                                  const SizedBox(height: 16),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.attach_money,
                                        color: Colors.green,
                                        size: 22,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'مبلغ دستمزد *',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: wageTextController,
                                    decoration: InputDecoration(
                                      labelText:
                                          'مبلغ دستمزد ${workType.label} (تومان)',
                                      border: const OutlineInputBorder(),
                                      errorText: _wageErrorText,
                                    ),
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      // Use the custom formatter here
                                      ThousandSeparatorInputFormatter(),
                                    ],
                                    onChanged: (value) {
                                      // با هر تغییر، سعی کن خطا را پاک کنی (اعتبارسنجی اصلی در ذخیره است)
                                      if (value.isNotEmpty &&
                                          _wageErrorText != null) {
                                        setState(() {
                                          _wageErrorText = null;
                                        });
                                      } else {
                                        setState(() {});
                                      }
                                    },
                                    //
                                  ),
                                  const Divider(height: 32),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('اضافه‌کار داشتم'),
                                    subtitle: Text(
                                      'نرخ ساعتی: ${settings.resolvedOvertimeHourlyRate.toPriceString()} تومان',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    secondary: const Icon(
                                      Icons.add_alarm,
                                      color: Colors.orange,
                                    ),
                                    value: hasOvertime,
                                    activeThumbColor: Colors.orange,
                                    onChanged: (value) {
                                      setState(() {
                                        hasOvertime = value;
                                        _overtimeHoursErrorText = null;
                                        _overtimeWageErrorText = null;
                                        if (value &&
                                            overtimeHoursController
                                                .text
                                                .isEmpty) {
                                          overtimeHoursController.text = '1';
                                          _overtimeWageTouched = false;
                                        }
                                        if (value && !_overtimeWageTouched) {
                                          _syncOvertimeWage(notify: false);
                                        }
                                      });
                                    },
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    child: hasOvertime
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Column(
                                              children: [
                                                TextField(
                                                  controller:
                                                      overtimeHoursController,
                                                  decoration: InputDecoration(
                                                    labelText: 'ساعت اضافه‌کار',
                                                    helperText:
                                                        'مبلغ اضافه‌کار خودکار = ساعت × نرخ ساعتی',
                                                    border:
                                                        const OutlineInputBorder(),
                                                    errorText:
                                                        _overtimeHoursErrorText,
                                                  ),
                                                  keyboardType:
                                                      const TextInputType.numberWithOptions(
                                                        decimal: true,
                                                      ),
                                                  onChanged:
                                                      _onOvertimeHoursChanged,
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller:
                                                      overtimeWageController,
                                                  decoration: InputDecoration(
                                                    labelText:
                                                        'مبلغ اضافه‌کار (تومان)',
                                                    border:
                                                        const OutlineInputBorder(),
                                                    errorText:
                                                        _overtimeWageErrorText,
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                  inputFormatters: [
                                                    ThousandSeparatorInputFormatter(),
                                                  ],
                                                  onChanged: (value) {
                                                    _overtimeWageTouched = true;
                                                    setState(() {
                                                      _overtimeWageErrorText =
                                                          null;
                                                    });
                                                  },
                                                ),
                                              ],
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            // کارت پیش‌نمایش زنده (فقط وقتی اضافه‌کار روشن است)
            if (worked && hasOvertime) ...[
              _WagePreviewCard(breakdown: _currentBreakdown()),
              const SizedBox(height: 16),
            ],

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'توضیحات',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'توضیحات کار انجام شده',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// پیش‌نمایش محاسبه بر اساس مقادیر فعلی فرم (با مبالغ ویرایش‌شده توسط کاربر).
  WageBreakdown _currentBreakdown() {
    final wageText = wageTextController.text.trim();
    return WageCalculator.compute(
      settings: settings,
      type: workType,
      overtimeHours: _parseHours(overtimeHoursController.text),
      shiftWageOverride: wageText.isEmpty ? null : _parseNumber(wageText),
      overtimeWageOverride: overtimeWageController.text.trim().isEmpty
          ? null
          : _parseNumber(overtimeWageController.text),
    );
  }

  @override
  void dispose() {
    wageTextController.dispose();
    overtimeHoursController.dispose();
    overtimeWageController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _saveWorkDay() {
    // بازنشانی پیام های خطا قبل از هر اعتبارسنجی
    setState(() {
      _employerErrorText = null;
      _wageErrorText = null;
      _overtimeHoursErrorText = null;
      _overtimeWageErrorText = null;
    });

    bool isValid = true;

    // 1. اعتبارسنجی انتخاب کارفرما (فقط اگر کار کرده باشد)
    if (worked && selectedEmployerId == null) {
      setState(() {
        _employerErrorText = 'لطفا یک کارفرما انتخاب کنید';
      });
      isValid = false;
    }

    // 2. اعتبارسنجی وارد کردن مبلغ دستمزد (فقط اگر کار کرده باشد)
    final String wageInput = wageTextController.text.replaceAll(',', '').trim();
    if (worked && wageInput.isEmpty) {
      setState(() {
        _wageErrorText = 'لطفا مبلغ دستمزد را وارد کنید';
      });
      isValid = false;
    }

    final int? wageValue = wageInput.isEmpty ? null : int.tryParse(wageInput);
    if (worked && wageInput.isNotEmpty && wageValue == null) {
      // اگر چیزی وارد شده اما قابل تبدیل به عدد نیست (مثلا فقط حروف)
      // ThousandSeparatorInputFormatter باید از این جلوگیری کند، اما برای اطمینان
      setState(() {
        _wageErrorText = 'مبلغ دستمزد نامعتبر است';
      });
      isValid = false;
    }

    // 3. اعتبارسنجی اضافه‌کار
    final double overtimeHours = _parseHours(overtimeHoursController.text);
    final String overtimeWageInput = overtimeWageController.text
        .replaceAll(',', '')
        .trim();
    final int? overtimeWageValue = overtimeWageInput.isEmpty
        ? null
        : int.tryParse(overtimeWageInput);

    if (worked && hasOvertime) {
      if (overtimeHours <= 0) {
        setState(() {
          _overtimeHoursErrorText = 'ساعت اضافه‌کار را وارد کنید';
        });
        isValid = false;
      }
      if (overtimeWageValue == null) {
        setState(() {
          _overtimeWageErrorText = 'مبلغ اضافه‌کار نامعتبر است';
        });
        isValid = false;
      }
    }

    // اگر اعتبارسنجی موفقیت آمیز نبود، از ادامه کار جلوگیری کن
    if (!isValid) {
      return;
    }

    // اگر `worked` نباشد، `employerId` و `wage` می‌توانند null باشند یا مقدار پیش‌فرض بگیرند
    final jalaliDate = JalaliUtils.formatFromJalali(widget.selectedDate);
    final breakdown = WageCalculator.compute(
      settings: settings,
      type: workType,
      overtimeHours: hasOvertime ? overtimeHours : 0,
      shiftWageOverride: wageValue,
      overtimeWageOverride: hasOvertime ? overtimeWageValue : null,
    );
    final workDay = WorkDayModel(
      jalaliDate: jalaliDate,
      employerId: worked
          ? selectedEmployerId
          : null, // اگر کار نکرده، کارفرما مهم نیست
      worked: worked,
      hours: worked ? settings.hoursFor(workType) : 0,
      workType: workType.key,
      overtimeHours: worked && hasOvertime ? overtimeHours : null,
      overtimeWage: worked && hasOvertime ? breakdown.overtimeWage : null,
      shiftWage: worked ? breakdown.shiftWage : null,
      wage: worked ? breakdown.total : null,
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
    );
    workDaysController.upsertDay(workDay);
    Get.back();
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأیید حذف'),
        content: const Text(
          'آیا مطمئن هستید که می‌خواهید اطلاعات این روز را حذف کنید؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغو'),
          ),
          ElevatedButton(
            onPressed: () {
              workDaysController.deleteByJalali(widget.selectedDate);
              Navigator.pop(context);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

/// انتخاب سه‌گانه نوع شیفت با آیکون (یک روز / نیم‌روز / شب‌کار).
class _ShiftTypeSelector extends StatelessWidget {
  const _ShiftTypeSelector({
    required this.value,
    required this.onChanged,
    required this.settings,
  });

  final WorkType value;
  final ValueChanged<WorkType> onChanged;
  final SettingsModel settings;

  IconData _iconFor(WorkType type) => switch (type) {
    WorkType.full => Icons.wb_sunny_outlined,
    WorkType.half => Icons.brightness_6_outlined,
    WorkType.night => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<WorkType>(
        showSelectedIcon: false,
        segments: WorkType.values
            .map(
              (type) => ButtonSegment<WorkType>(
                value: type,
                icon: Icon(_iconFor(type), size: 20),
                label: Text(type.label),
                tooltip: '${settings.wageFor(type).toPriceString()} تومان',
              ),
            )
            .toList(),
        selected: {value},
        onSelectionChanged: (selection) => onChanged(selection.first),
        style: ButtonStyle(
          visualDensity: VisualDensity.comfortable,
          textStyle: WidgetStatePropertyAll(theme.textTheme.bodyMedium),
        ),
      ),
    );
  }
}

/// کارت پیش‌نمایش زنده دستمزد: شیفت + اضافه‌کار = جمع.
class _WagePreviewCard extends StatelessWidget {
  const _WagePreviewCard({required this.breakdown});

  final WageBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <Widget>[
      _row(
        theme,
        label: 'دستمزد ${breakdown.type.label}',
        value: '${breakdown.shiftWage.toPriceString()} تومان',
      ),
      if (breakdown.hasOvertime)
        _row(
          theme,
          label:
              'اضافه‌کار ${_hoursText(breakdown.overtimeHours)} ساعت '
              '(${_hoursText(breakdown.overtimeHours)} × ${breakdown.overtimeRate.toPriceString()})',
          value: '${breakdown.overtimeWage.toPriceString()} تومان',
        ),
    ];

    return Card(
      elevation: 4,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.receipt_long, color: Colors.blue, size: 22),
                SizedBox(width: 8),
                Text(
                  'پیش‌نمایش دستمزد',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...rows,
            const Divider(),
            _row(
              theme,
              label: 'جمع دستمزد',
              value: '${breakdown.total.toPriceString()} تومان',
              highlight: true,
            ),
          ],
        ),
      ),
    );
  }

  String _hoursText(double hours) => hours == hours.roundToDouble()
      ? hours.toInt().toString()
      : hours.toString();

  Widget _row(
    ThemeData theme, {
    required String label,
    required String value,
    bool highlight = false,
  }) {
    final style = highlight
        ? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          )
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
