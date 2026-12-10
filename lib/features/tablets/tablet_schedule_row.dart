import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/theme/app_colors.dart';

/// Displays a scheduled tablet row with three-tier stock visuals and clock pill.
class TabletScheduleRow extends StatelessWidget {
  const TabletScheduleRow({
    super.key,
    required this.item,
    required this.onToggleGiven,
    required this.onTapTime,
    required this.onTapRestock,
    this.isQuickEditMode = false,
    this.onTapDetails,
    this.onAdjustStock,
    this.onTapExtraDose,
    this.onTapEdit,
    this.onTapDelete,
  });

  final ScheduledTabletItem item;
  final VoidCallback onToggleGiven;
  final VoidCallback onTapTime;
  final VoidCallback onTapRestock;
  final bool isQuickEditMode;
  final VoidCallback? onTapDetails;
  final ValueChanged<int>? onAdjustStock;
  final VoidCallback? onTapExtraDose;
  final VoidCallback? onTapEdit;
  final VoidCallback? onTapDelete;

  /// Formats 24-hour clock values into 12-hour `HH:MM AM/PM` strings.
  static String formatClock12h(int hour, int minute) {
    final String period = hour >= 12 ? 'PM' : 'AM';
    final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final String hh = hour12.toString().padLeft(2, '0');
    final String mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm $period';
  }

  @override
  Widget build(BuildContext context) {
    final StockTier tier = item.stockTier;
    final _RowPalette palette = _RowPalette.fromTier(tier);
    final bool showRestockCta =
        tier == StockTier.finished && !item.givenToday;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 240),
      opacity: item.givenToday ? 0.60 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.rowFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: palette.rowBorder,
            width: palette.borderWidth,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showRestockCta)
                  _RestockButton(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onTapRestock();
                    },
                  )
                else
                  _AnimatedDoseCheckbox(
                    checked: item.givenToday,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      onToggleGiven();
                    },
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTapDetails,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.tablet.tabletName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.30,
                            letterSpacing: -0.2,
                            color: item.givenToday
                                ? AppColors.inkMuted
                                : AppColors.inkPrimary,
                            decoration: item.givenToday
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: AppColors.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.tablet.dosageNote,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            height: 1.35,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _StockStatusPill(
                          quantity: item.tablet.pendingQuantity,
                          tier: tier,
                          palette: palette,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _TimeWheelPill(
                  label: formatClock12h(
                    item.schedule.hour,
                    item.schedule.minute,
                  ),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTapTime();
                  },
                ),
              ],
            ),
            if (isQuickEditMode) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.subtleDivider),
              const SizedBox(height: 8),
              _QuickEditActionBar(
                onAdjustStock: onAdjustStock,
                onTapExtraDose: onTapExtraDose,
                onTapEdit: onTapEdit,
                onTapDelete: onTapDelete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedDoseCheckbox extends StatelessWidget {
  const _AnimatedDoseCheckbox({
    required this.checked,
    required this.onTap,
  });

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: checked,
      label: checked ? 'Undo dose given' : 'Mark dose given',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: checked
                    ? AppColors.electricViolet
                    : Colors.transparent,
                border: Border.all(
                  color: checked
                      ? AppColors.orchidMagenta
                      : const Color(0xFFCBD5E1),
                  width: 2.0,
                ),
              ),
              child: checked
                  ? const Center(
                      child: Icon(
                        CupertinoIcons.checkmark,
                        size: 16,
                        color: AppColors.pureWhite,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _RestockButton extends StatelessWidget {
  const _RestockButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Restock tablet',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.studioCrimson,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '+ Restock',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  color: AppColors.pureWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StockStatusPill extends StatelessWidget {
  const _StockStatusPill({
    required this.quantity,
    required this.tier,
    required this.palette,
  });

  final int quantity;
  final StockTier tier;
  final _RowPalette palette;

  String get _label {
    switch (tier) {
      case StockTier.normal:
        return '$quantity left';
      case StockTier.lowStock:
        return '$quantity left • Low';
      case StockTier.finished:
        return '0 left • Buy New';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: palette.badgeFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1.0,
          letterSpacing: 0.1,
          color: palette.badgeText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _TimeWheelPill extends StatelessWidget {
  const _TimeWheelPill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Change reminder time $label',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.violetTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.violetBorder,
                  width: 1.0,
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  letterSpacing: 0.1,
                  color: AppColors.electricViolet,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickEditActionBar extends StatelessWidget {
  const _QuickEditActionBar({
    required this.onAdjustStock,
    required this.onTapExtraDose,
    required this.onTapEdit,
    required this.onTapDelete,
  });

  final ValueChanged<int>? onAdjustStock;
  final VoidCallback? onTapExtraDose;
  final VoidCallback? onTapEdit;
  final VoidCallback? onTapDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QuickEditPill(
          label: '-1',
          semanticsLabel: 'Decrease stock',
          background: AppColors.softSlateFill,
          foreground: AppColors.inkPrimary,
          onTap: () {
            HapticFeedback.selectionClick();
            onAdjustStock?.call(-1);
          },
        ),
        const SizedBox(width: 6),
        _QuickEditPill(
          label: '+1',
          semanticsLabel: 'Increase stock',
          background: AppColors.softSlateFill,
          foreground: AppColors.inkPrimary,
          onTap: () {
            HapticFeedback.selectionClick();
            onAdjustStock?.call(1);
          },
        ),
        const SizedBox(width: 8),
        _QuickEditPill(
          label: '+ Extra',
          semanticsLabel: 'Log extra dose',
          background: AppColors.violetTint,
          foreground: AppColors.electricViolet,
          onTap: () {
            HapticFeedback.lightImpact();
            onTapExtraDose?.call();
          },
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: 'Edit tablet',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              onTapEdit?.call();
            },
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  CupertinoIcons.pencil,
                  size: 18,
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Semantics(
          button: true,
          label: 'Delete tablet',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.mediumImpact();
              onTapDelete?.call();
            },
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(
                  CupertinoIcons.trash,
                  size: 18,
                  color: AppColors.studioCrimson,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickEditPill extends StatelessWidget {
  const _QuickEditPill({
    required this.label,
    required this.semanticsLabel,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.0,
              color: foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowPalette {
  const _RowPalette({
    required this.rowFill,
    required this.rowBorder,
    required this.borderWidth,
    required this.badgeFill,
    required this.badgeText,
  });

  final Color rowFill;
  final Color rowBorder;
  final double borderWidth;
  final Color badgeFill;
  final Color badgeText;

  factory _RowPalette.fromTier(StockTier tier) {
    switch (tier) {
      case StockTier.normal:
        return const _RowPalette(
          rowFill: AppColors.porcelainSurface,
          rowBorder: AppColors.hairlineBorder,
          borderWidth: 1.0,
          badgeFill: AppColors.softSlateFill,
          badgeText: AppColors.inkSecondary,
        );
      case StockTier.lowStock:
        return const _RowPalette(
          rowFill: AppColors.pureWhite,
          rowBorder: AppColors.amberBorder,
          borderWidth: 1.0,
          badgeFill: AppColors.amberTint,
          badgeText: AppColors.amberText,
        );
      case StockTier.finished:
        return const _RowPalette(
          rowFill: AppColors.pureWhite,
          rowBorder: AppColors.studioCrimson,
          borderWidth: 1.2,
          badgeFill: AppColors.crimsonTint,
          badgeText: AppColors.studioCrimson,
        );
    }
  }
}
