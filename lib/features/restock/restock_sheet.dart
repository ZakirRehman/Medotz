import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';

/// Pure-White frosted-glass bottom sheet for strip restocking.
class RestockSheet extends ConsumerStatefulWidget {
  const RestockSheet({super.key, required this.tablet});

  final Tablet tablet;

  static Future<void> show(
    BuildContext context, {
    required Tablet tablet,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RestockSheet(tablet: tablet),
    );
  }

  @override
  ConsumerState<RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends ConsumerState<RestockSheet> {
  static const List<int> _presets = [10, 20, 30];
  late final TextEditingController _customController;
  int _selectedAmount = 10;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _customController = TextEditingController(text: '10');
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _selectPreset(int amount) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedAmount = amount;
      _customController.text = '$amount';
    });
  }

  Future<void> _confirmRestock() async {
    final int amount = int.tryParse(_customController.text.trim()) ?? 0;
    if (amount <= 0) return;

    setState(() => _isSaving = true);
    HapticFeedback.heavyImpact();
    await ref.read(databaseProvider).restockTablet(
          tabletId: widget.tablet.id,
          addedQuantity: amount,
        );
    await NotificationService.instance.cancelRefillAlert(widget.tablet.id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final int parsedAmount = int.tryParse(_customController.text.trim()) ?? 0;

    return PureWhiteSheetContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Restock ${widget.tablet.tabletName}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.3,
              color: AppColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Current stock: ${widget.tablet.pendingQuantity} left',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.inkSecondary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (int i = 0; i < _presets.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectPreset(_presets[i]),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.violetTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _selectedAmount == _presets[i]
                              ? AppColors.electricViolet
                              : AppColors.violetBorder,
                          width: _selectedAmount == _presets[i] ? 1.6 : 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+${_presets[i]} tabs',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.electricViolet,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _customController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              setState(() {
                _selectedAmount = int.tryParse(value.trim()) ?? 0;
              });
            },
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.inkPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              labelText: 'Custom quantity',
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
                  (_isSaving || parsedAmount <= 0) ? null : _confirmRestock,
              child: const Text(
                'Confirm Restock',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
