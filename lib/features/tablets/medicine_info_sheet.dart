import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/medicine/medicine_info_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';

/// Pure-White frosted-glass sheet displaying cached medicine purpose & usage.
class MedicineInfoSheet extends ConsumerStatefulWidget {
  const MedicineInfoSheet({super.key, required this.tablet});

  final Tablet tablet;

  static Future<void> show(
    BuildContext context, {
    required Tablet tablet,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MedicineInfoSheet(tablet: tablet),
    );
  }

  @override
  ConsumerState<MedicineInfoSheet> createState() => _MedicineInfoSheetState();
}

class _MedicineInfoSheetState extends ConsumerState<MedicineInfoSheet> {
  late String? _purposeSummary;
  late String? _usageInstructions;
  late String? _infoSource;
  bool _isLookingUp = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _purposeSummary = widget.tablet.purposeSummary;
    _usageInstructions = widget.tablet.usageInstructions;
    _infoSource = widget.tablet.infoSource;
  }

  bool get _hasInfo =>
      (_purposeSummary != null && _purposeSummary!.trim().isNotEmpty) ||
      (_usageInstructions != null && _usageInstructions!.trim().isNotEmpty);

  Future<void> _lookupOnline() async {
    HapticFeedback.selectionClick();
    setState(() {
      _isLookingUp = true;
      _statusMessage = null;
    });

    final MedicineInfoResult? result = await ref
        .read(medicineInfoServiceProvider)
        .fetchByName(widget.tablet.tabletName);

    if (!mounted) return;

    if (result == null ||
        (result.purposeSummary.isEmpty && result.usageInstructions.isEmpty)) {
      setState(() {
        _isLookingUp = false;
        _statusMessage =
            'No offline cache or OpenFDA entry found. You can enter notes manually in Edit Tablet.';
      });
      return;
    }

    await ref.read(databaseProvider).updateTabletMedicineInfo(
          tabletId: widget.tablet.id,
          purposeSummary: result.purposeSummary,
          usageInstructions: result.usageInstructions,
          infoSource: result.infoSource,
        );

    if (!mounted) return;
    setState(() {
      _isLookingUp = false;
      _purposeSummary = result.purposeSummary;
      _usageInstructions = result.usageInstructions;
      _infoSource = result.infoSource;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String resolvedSource =
        (_infoSource != null && _infoSource!.trim().isNotEmpty)
            ? _infoSource!.trim()
            : 'Saved Offline';

    return PureWhiteSheetContainer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.tablet.tabletName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: -0.3,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.tablet.dosageNote,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(
                      child: Icon(
                        CupertinoIcons.xmark,
                        size: 18,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_hasInfo) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.violetTint,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.violetBorder,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          CupertinoIcons.doc_text_search,
                          size: 13,
                          color: AppColors.electricViolet,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          resolvedSource,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricViolet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_purposeSummary != null && _purposeSummary!.trim().isNotEmpty)
                _InfoSectionCard(
                  title: "Why It's Used",
                  body: _purposeSummary!.trim(),
                  icon: CupertinoIcons.heart,
                ),
              if (_purposeSummary != null &&
                  _purposeSummary!.trim().isNotEmpty &&
                  _usageInstructions != null &&
                  _usageInstructions!.trim().isNotEmpty)
                const SizedBox(height: 10),
              if (_usageInstructions != null &&
                  _usageInstructions!.trim().isNotEmpty)
                _InfoSectionCard(
                  title: 'When & How to Take',
                  body: _usageInstructions!.trim(),
                  icon: CupertinoIcons.clock,
                ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.porcelainSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.hairlineBorder,
                    width: 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'No cached medicine guide yet',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Look up general purpose and usage details from OpenFDA or add your own notes in Edit Tablet.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _statusMessage!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.amberText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 42,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.electricViolet,
                          foregroundColor: AppColors.pureWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLookingUp ? null : _lookupOnline,
                        icon: _isLookingUp
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.pureWhite,
                                ),
                              )
                            : const Icon(CupertinoIcons.sparkles, size: 16),
                        label: Text(
                          _isLookingUp ? 'Looking up...' : 'Auto-Fill Info',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.porcelainSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.hairlineBorder,
                  width: 1.0,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    CupertinoIcons.info_circle,
                    size: 16,
                    color: AppColors.inkSecondary,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "General reference only — follow your doctor's prescription",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  const _InfoSectionCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.porcelainSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairlineBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.electricViolet),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
