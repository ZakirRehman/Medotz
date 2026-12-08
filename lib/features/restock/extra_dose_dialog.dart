import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';

/// Frosted-white bottom sheet for logging an unscheduled extra dose.
class ExtraDoseDialog extends ConsumerStatefulWidget {
  const ExtraDoseDialog({super.key, required this.tablet});

  final Tablet tablet;

  static Future<void> show(
    BuildContext context, {
    required Tablet tablet,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExtraDoseDialog(tablet: tablet),
    );
  }

  @override
  ConsumerState<ExtraDoseDialog> createState() => _ExtraDoseDialogState();
}

class _ExtraDoseDialogState extends ConsumerState<ExtraDoseDialog> {
  late final TextEditingController _customController;
  late bool _isCustom;
  late int _amount;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final int defaultDose =
        widget.tablet.dosePerIntake > 0 ? widget.tablet.dosePerIntake : 1;
    _amount = defaultDose;
    _isCustom = defaultDose != 1 && defaultDose != 2;
    _customController = TextEditingController(text: '$defaultDose');
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final int qty = _isCustom
        ? (int.tryParse(_customController.text.trim()) ?? 0)
        : _amount;
    if (qty <= 0) return;

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();
    final AppDatabase db = ref.read(databaseProvider);
    final DoseToggleOutcome outcome = await db.logExtraDose(
      tabletId: widget.tablet.id,
      customAmount: qty,
    );
    final Parent? parent = await db.getParentById(widget.tablet.parentId);
    await NotificationService.instance.handleStockTransitionAlert(
      parentName: parent?.name ?? 'Parent',
      outcome: outcome,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final int effectiveAmount = _isCustom
        ? (int.tryParse(_customController.text.trim()) ?? 0)
        : _amount;

    return PureWhiteSheetContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Log Extra Dose',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.3,
              color: AppColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.tablet.tabletName} • ${widget.tablet.pendingQuantity} left (does not alter scheduled ticks)',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ExtraDoseChip(
                label: '1 tab',
                selected: !_isCustom && _amount == 1,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _isCustom = false;
                    _amount = 1;
                  });
                },
              ),
              const SizedBox(width: 10),
              _ExtraDoseChip(
                label: '2 tabs',
                selected: !_isCustom && _amount == 2,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _isCustom = false;
                    _amount = 2;
                  });
                },
              ),
              const SizedBox(width: 10),
              _ExtraDoseChip(
                label: 'Custom',
                selected: _isCustom,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _isCustom = true);
                },
              ),
            ],
          ),
          if (_isCustom) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _customController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.inkPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                labelText: 'Extra tablets taken',
                labelStyle: const TextStyle(
                  color: AppColors.inkSecondary,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: AppColors.porcelainSurface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.hairlineBorder,
                    width: 1.0,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.electricViolet,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.electricViolet,
                foregroundColor: AppColors.pureWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed:
                  (_isSaving || effectiveAmount <= 0) ? null : _submit,
              child: const Text(
                'Deduct Extra Dose',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExtraDoseChip extends StatelessWidget {
  const _ExtraDoseChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: selected ? AppColors.violetTint : AppColors.porcelainSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.electricViolet
                  : AppColors.hairlineBorder,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color:
                  selected ? AppColors.electricViolet : AppColors.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
