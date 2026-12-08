import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medots/core/theme/app_colors.dart';

/// Minimalist Pure-White 7-day calendar strip (`Mon`–`Sun`) with month picker.
class WeekCalendarStrip extends StatelessWidget {
  const WeekCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onOpenMonthPicker,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onOpenMonthPicker;

  static const List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthLabels = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime normalizedSelected = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final bool isTodaySelected = _isSameDay(normalizedSelected, today);
    final DateTime monday = normalizedSelected.subtract(
      Duration(days: normalizedSelected.weekday - DateTime.monday),
    );
    final List<DateTime> weekDays = List<DateTime>.generate(
      7,
      (index) => DateTime(monday.year, monday.month, monday.day + index),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairlineBorder, width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isTodaySelected)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_monthLabels[normalizedSelected.month - 1]} ${normalizedSelected.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectDate(today);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.violetTint,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.violetBorder,
                          width: 1.0,
                        ),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.electricViolet,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              for (int i = 0; i < weekDays.length; i++)
                Expanded(
                  child: _DayPill(
                    weekdayLabel: _weekdayLabels[i],
                    dayNumber: weekDays[i].day,
                    isSelected: _isSameDay(weekDays[i], normalizedSelected),
                    isToday: _isSameDay(weekDays[i], today),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectDate(weekDays[i]);
                    },
                  ),
                ),
              const SizedBox(width: 2),
              Semantics(
                button: true,
                label: 'Open month calendar picker',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onOpenMonthPicker();
                  },
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.porcelainSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.hairlineBorder,
                            width: 1.0,
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.calendar,
                          size: 17,
                          color: AppColors.electricViolet,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.weekdayLabel,
    required this.dayNumber,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final String weekdayLabel;
  final int dayNumber;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fillColor = isSelected
        ? AppColors.electricViolet
        : (isToday ? AppColors.violetTint : Colors.transparent);
    final Color numberColor = isSelected
        ? AppColors.pureWhite
        : (isToday ? AppColors.electricViolet : AppColors.inkPrimary);
    final Color labelColor = isSelected
        ? AppColors.pureWhite.withValues(alpha: 0.90)
        : AppColors.inkSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weekdayLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.1,
                color: labelColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.1,
                color: numberColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 3),
            if (isToday && !isSelected)
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.electricViolet,
                ),
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
