import 'package:flutter/material.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart' as sh;

import '../models/date_range.dart';

/// نوار فیلتر مشترک: انتخاب کارفرما و بازه‌ی تاریخ (از / تا) برای صفحات گزارش.
class SharedFilterBar extends StatefulWidget {
  /// کنترلر کارفرماها برای دراپ‌داون انتخاب کارفرما.
  final dynamic employersController;

  /// شناسه‌ی کارفرمای انتخاب‌شده؛ null یعنی همه.
  final int? initialSelectedEmployerId;

  /// بازه‌ی تاریخ فعال.
  final DateRange initialRange;

  /// زمانی که کارفرما تغییر می‌کند صدا زده می‌شود.
  final ValueChanged<int?> onEmployerChanged;

  /// زمانی که بازه‌ی تاریخ تغییر می‌کند صدا زده می‌شود.
  final ValueChanged<DateRange> onRangeChanged;

  /// سازنده SharedFilterBar.
  const SharedFilterBar({
    super.key,
    required this.employersController,
    required this.initialSelectedEmployerId,
    required this.initialRange,
    required this.onEmployerChanged,
    required this.onRangeChanged,
  });

  @override
  State<SharedFilterBar> createState() => _SharedFilterBarState();
}

class _SharedFilterBarState extends State<SharedFilterBar> {
  late int? _selectedEmployerId;
  late DateRange _range;

  @override
  void initState() {
    super.initState();
    _selectedEmployerId = widget.initialSelectedEmployerId;
    _range = widget.initialRange;
  }

  @override
  void didUpdateWidget(covariant SharedFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSelectedEmployerId !=
        oldWidget.initialSelectedEmployerId) {
      _selectedEmployerId = widget.initialSelectedEmployerId;
    }
    if (widget.initialRange != oldWidget.initialRange) {
      _range = widget.initialRange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<int?>(
              initialValue: _selectedEmployerId,
              decoration: const InputDecoration(
                labelText: 'کارفرما',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('همه کارفرماها'),
                ),
                ...widget.employersController.employers
                    .map<DropdownMenuItem<int?>>(
                      (e) => DropdownMenuItem<int?>(
                        value: e.key as int?,
                        child: Text(e.value.name),
                      ),
                    ),
              ],
              onChanged: (v) {
                setState(() => _selectedEmployerId = v);
                widget.onEmployerChanged(v);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 8),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(_range.label, overflow: TextOverflow.ellipsis),
              onPressed: () async {
                final picked = await _showRangeSheet(context, _range);
                if (picked != null) {
                  setState(() => _range = picked);
                  widget.onRangeChanged(picked);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// برچسب‌های پریست‌های آماده.
const List<String> _kPresets = [
  'این ماه',
  'ماه گذشته',
  '۳۰ روز اخیر',
  'انتخاب دلخواه',
];

/// نمایش برگه‌ی پایین (bottom sheet) انتخاب بازه‌ی تاریخ.
/// بازه‌ی انتخاب‌شده را برمی‌گرداند یا در صورت لغو null.
Future<DateRange?> _showRangeSheet(BuildContext context, DateRange current) {
  return showModalBottomSheet<DateRange>(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'بازه‌ی گزارش',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            ..._kPresets.map((p) {
              if (p != 'انتخاب دلخواه') {
                return ListTile(
                  title: Text(p),
                  onTap: () => Navigator.pop(ctx, _presetRange(p, current)),
                );
              }
              // حالت دلخواه: دو پیکر «از» و «تا».
              return ListTile(
                title: const Text('انتخاب دلخواه (از / تا)'),
                onTap: () async {
                  final now = sh.Jalali.now();
                  final initialFrom = await sh.showPersianDatePicker(
                    context: ctx,
                    initialDate: current.from,
                    firstDate: sh.Jalali(now.year - 5, 1, 1),
                    lastDate: sh.Jalali(now.year, 12, 29),
                  );
                  if (initialFrom == null || !ctx.mounted) return;
                  final initialTo = await sh.showPersianDatePicker(
                    context: ctx,
                    initialDate: current.to.compareTo(initialFrom) >= 0
                        ? current.to
                        : initialFrom,
                    firstDate: initialFrom,
                    lastDate: sh.Jalali(now.year, 12, 29),
                  );
                  if (initialTo == null || !ctx.mounted) return;
                  if (ctx.mounted) {
                    Navigator.pop(ctx, DateRange(initialFrom, initialTo));
                  }
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

/// ساخت بازه از روی نام پریست.
DateRange? _presetRange(String preset, DateRange current) {
  final now = sh.Jalali.now();
  switch (preset) {
    case 'این ماه':
      return DateRange.currentMonth();
    case 'ماه گذشته':
      final prev = now.month == 1
          ? sh.Jalali(now.year - 1, 12, 1)
          : sh.Jalali(now.year, now.month - 1, 1);
      return DateRange.wholeMonth(prev);
    case '۳۰ روز اخیر':
      return DateRange(now - 30, now);
    default:
      return current;
  }
}
