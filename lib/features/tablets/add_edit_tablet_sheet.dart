import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/medicine/medicine_info_service.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:medots/features/tablets/medicine_scanner_sheet.dart';
import 'package:medots/features/tablets/tablet_schedule_row.dart';

/// Pure-White frosted-glass sheet for adding or editing a tablet & its slots.
class AddEditTabletSheet extends ConsumerStatefulWidget {
  const AddEditTabletSheet({
    super.key,
    required this.parentId,
    this.existingItem,
  });

  final int parentId;
  final ScheduledTabletItem? existingItem;

  static Future<void> show(
    BuildContext context, {
    required int parentId,
    ScheduledTabletItem? existingItem,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTabletSheet(
        parentId: parentId,
        existingItem: existingItem,
      ),
    );
  }

  @override
  ConsumerState<AddEditTabletSheet> createState() => _AddEditTabletSheetState();
}

class _AddEditTabletSheetState extends ConsumerState<AddEditTabletSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _purposeController;
  late final TextEditingController _usageController;
  late int _pendingQuantity;
  late int _dosePerIntake;
  late int _lowStockThreshold;
  late List<({int hour, int minute})> _timeSlots;
  String? _infoSource;
  String? _lastScannedBarcode;
  bool _hasEditedSlots = false;
  bool _isLookingUpInfo = false;
  bool _isSaving = false;
  String? _lookupFeedback;
  String? _errorText;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final Tablet? existingTablet = widget.existingItem?.tablet;
    _nameController = TextEditingController(
      text: existingTablet?.tabletName ?? '',
    );
    _dosageController = TextEditingController(
      text: existingTablet?.dosageNote ?? '',
    );
    _purposeController = TextEditingController(
      text: existingTablet?.purposeSummary ?? '',
    );
    _usageController = TextEditingController(
      text: existingTablet?.usageInstructions ?? '',
    );
    _infoSource = existingTablet?.infoSource;
    _pendingQuantity = existingTablet?.pendingQuantity ?? 10;
    _dosePerIntake = existingTablet?.dosePerIntake ?? 1;
    _lowStockThreshold = existingTablet?.lowStockThreshold ?? 5;

    final DoseSchedule? seedSchedule = widget.existingItem?.schedule;
    _timeSlots = seedSchedule != null
        ? [(hour: seedSchedule.hour, minute: seedSchedule.minute)]
        : [(hour: 8, minute: 30)];

    if (existingTablet != null) {
      _loadAllSchedules(existingTablet.id);
    }
  }

  Future<void> _loadAllSchedules(int tabletId) async {
    final schedules =
        await ref.read(databaseProvider).getSchedulesForTablet(tabletId);
    if (!mounted || _hasEditedSlots || schedules.isEmpty) return;
    setState(() {
      _timeSlots = schedules
          .where((s) => s.isActive)
          .map((s) => (hour: s.hour, minute: s.minute))
          .toList();
      if (_timeSlots.isEmpty) {
        _timeSlots = [(hour: 8, minute: 30)];
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _purposeController.dispose();
    _usageController.dispose();
    super.dispose();
  }

  Future<void> _openScanner() async {
    HapticFeedback.selectionClick();
    final MedicineScanResult? result = await MedicineScannerSheet.show(context);
    if (!mounted || result == null) return;

    final MedicineInfoResult? info = result.info;
    setState(() {
      _errorText = null;
      if (info != null) {
        _lastScannedBarcode = null;
        if (info.displayName.isNotEmpty) {
          _nameController.text = info.displayName;
        }
        if (info.dosageNote != null && info.dosageNote!.isNotEmpty) {
          _dosageController.text = info.dosageNote!;
        }
        if (info.purposeSummary.isNotEmpty) {
          _purposeController.text = info.purposeSummary;
        }
        if (info.usageInstructions.isNotEmpty) {
          _usageController.text = info.usageInstructions;
        }
        _infoSource = info.infoSource;
        if (info.suggestedQuantity != null) {
          _pendingQuantity = info.suggestedQuantity!;
        }
        if (info.suggestedTime != null) {
          _hasEditedSlots = true;
          _timeSlots = [info.suggestedTime!];
        }
        _lookupFeedback = info.fromCache
            ? 'Loaded from offline cache (${info.infoSource}).'
            : 'Auto-filled from ${info.infoSource}.';
      } else {
        final String raw = result.rawCode.trim();
        _lastScannedBarcode = raw.isEmpty ? null : raw;
        if (raw.isNotEmpty && !RegExp(r'^[\d-]+$').hasMatch(raw)) {
          _nameController.text = raw;
        }
        _lookupFeedback = _lastScannedBarcode != null
            ? 'Scanned "$_lastScannedBarcode" — enter tablet name below to auto-fill & link this barcode.'
            : 'No barcode detected. Enter tablet details below.';
      }
    });
  }

  Future<void> _autoFillByName() async {
    final String query = _nameController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _errorText = 'Enter a tablet name first to auto-fill info.';
      });
      return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _isLookingUpInfo = true;
      _errorText = null;
      _lookupFeedback = null;
    });

    final MedicineInfoResult? info =
        await ref.read(medicineInfoServiceProvider).fetchByName(query);

    if (!mounted) return;
    setState(() {
      _isLookingUpInfo = false;
      if (info == null) {
        _lookupFeedback =
            'Offline or no OpenFDA match found. You can fill notes manually.';
        return;
      }
      if (info.purposeSummary.isNotEmpty) {
        _purposeController.text = info.purposeSummary;
      }
      if (info.usageInstructions.isNotEmpty) {
        _usageController.text = info.usageInstructions;
      }
      _infoSource = info.infoSource;
      _lookupFeedback = info.fromCache
          ? 'Loaded from offline cache (${info.infoSource}).'
          : 'Auto-filled from ${info.infoSource}.';
    });
  }

  Future<void> _pickAndAddTimeSlot() async {
    final DateTime now = DateTime.now();
    DateTime selected = DateTime(now.year, now.month, now.day, 8, 30);

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        return Container(
          height: 290,
          decoration: const BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppColors.hairlineBorder, width: 1.0),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        onPressed: () => Navigator.of(popupContext).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: AppColors.inkSecondary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _hasEditedSlots = true;
                            final slot = (
                              hour: selected.hour,
                              minute: selected.minute,
                            );
                            final bool exists = _timeSlots.any(
                              (s) =>
                                  s.hour == slot.hour &&
                                  s.minute == slot.minute,
                            );
                            if (!exists) {
                              _timeSlots = [..._timeSlots, slot]
                                ..sort(
                                  (a, b) => (a.hour * 60 + a.minute)
                                      .compareTo(b.hour * 60 + b.minute),
                                );
                            }
                          });
                          Navigator.of(popupContext).pop();
                        },
                        child: const Text(
                          'Add Time',
                          style: TextStyle(
                            color: AppColors.electricViolet,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.subtleDivider),
                Expanded(
                  child: CupertinoTheme(
                    data: const CupertinoThemeData(
                      brightness: Brightness.light,
                      primaryColor: AppColors.electricViolet,
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.time,
                      initialDateTime: selected,
                      onDateTimeChanged: (dt) => selected = dt,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Please enter a tablet name.');
      return;
    }
    if (_timeSlots.isEmpty) {
      setState(() => _errorText = 'Add at least 1 reminder time.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    HapticFeedback.mediumImpact();
    final AppDatabase db = ref.read(databaseProvider);
    final String dosageNote = _dosageController.text.trim().isEmpty
        ? '1 tab'
        : _dosageController.text.trim();
    final String purposeSummary = _purposeController.text.trim();
    final String usageInstructions = _usageController.text.trim();
    final String resolvedSource = (_infoSource != null &&
            _infoSource!.trim().isNotEmpty)
        ? _infoSource!.trim()
        : ((purposeSummary.isNotEmpty || usageInstructions.isNotEmpty)
            ? 'Caregiver Note'
            : '');
    final Parent? parent = await db.getParentById(widget.parentId);
    final String parentName = parent?.name ?? 'Parent';

    late final int savedTabletId;
    List<DoseSchedule> removedSchedules = const [];

    if (_isEditing) {
      savedTabletId = widget.existingItem!.tablet.id;
      final List<DoseSchedule> previousSchedules =
          await db.getSchedulesForTablet(savedTabletId);
      await db.updateTabletWithSchedules(
        tabletId: savedTabletId,
        tabletName: name,
        dosageNote: dosageNote,
        pendingQuantity: _pendingQuantity,
        dosePerIntake: _dosePerIntake,
        lowStockThreshold: _lowStockThreshold,
        timeSlots: _timeSlots,
        purposeSummary: purposeSummary,
        usageInstructions: usageInstructions,
        infoSource: resolvedSource,
      );
      final List<DoseSchedule> currentSchedules =
          await db.getSchedulesForTablet(savedTabletId);
      final Set<int> currentIds = currentSchedules.map((s) => s.id).toSet();
      removedSchedules = previousSchedules
          .where((s) => !currentIds.contains(s.id))
          .toList();
    } else {
      savedTabletId = await db.createTabletWithSchedules(
        parentId: widget.parentId,
        tabletName: name,
        dosageNote: dosageNote,
        pendingQuantity: _pendingQuantity,
        dosePerIntake: _dosePerIntake,
        lowStockThreshold: _lowStockThreshold,
        timeSlots: _timeSlots,
        purposeSummary: purposeSummary,
        usageInstructions: usageInstructions,
        infoSource: resolvedSource,
      );
    }

    for (final DoseSchedule removed in removedSchedules) {
      await NotificationService.instance.cancelSchedule(removed.id);
    }

    if (_lastScannedBarcode != null && name.isNotEmpty) {
      await ref.read(medicineInfoServiceProvider).cacheCustomBarcode(
            rawBarcode: _lastScannedBarcode!,
            tabletName: name,
            dosageNote: dosageNote,
            purposeSummary: purposeSummary,
            usageInstructions: usageInstructions,
          );
    }

    final Tablet? savedTablet = await db.getTabletById(savedTabletId);
    if (savedTablet != null) {
      final List<DoseSchedule> savedSchedules =
          await db.getSchedulesForTablet(savedTabletId);
      for (final DoseSchedule schedule in savedSchedules) {
        if (schedule.isActive) {
          await NotificationService.instance.scheduleDailyDose(
            scheduleId: schedule.id,
            parentName: parentName,
            tablet: savedTablet,
            hour: schedule.hour,
            minute: schedule.minute,
          );
        }
      }
      await NotificationService.instance.handleStockTransitionAlert(
        parentName: parentName,
        outcome: DoseToggleOutcome(
          tablet: savedTablet,
          givenToday: false,
          stockTier: computeStockTier(savedTablet),
        ),
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteTablet() async {
    final Tablet? tablet = widget.existingItem?.tablet;
    if (tablet == null) return;
    HapticFeedback.mediumImpact();
    final AppDatabase db = ref.read(databaseProvider);
    final List<DoseSchedule> schedules = await db.getSchedulesForTablet(tablet.id);
    await db.deleteTablet(tablet.id);
    for (final DoseSchedule schedule in schedules) {
      await NotificationService.instance.cancelSchedule(schedule.id);
    }
    await NotificationService.instance.cancelRefillAlert(tablet.id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PureWhiteSheetContainer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit Tablet' : 'Add Tablet',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      letterSpacing: -0.3,
                      color: AppColors.inkPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _openScanner,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.violetTint,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.violetBorder,
                        width: 1.0,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.qrcode_viewfinder,
                          size: 16,
                          color: AppColors.electricViolet,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Scan QR / Barcode',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricViolet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _LightFieldLabel('Tablet Name'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.inkPrimary,
                    ),
                    decoration: _porcelainInputDecoration('e.g., Metformin 500mg'),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _isLookingUpInfo ? null : _autoFillByName,
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.violetTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.violetBorder,
                        width: 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: _isLookingUpInfo
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.electricViolet,
                            ),
                          )
                        : const Text(
                            'Auto-Fill Info',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.electricViolet,
                            ),
                          ),
                  ),
                ),
              ],
            ),
            if (_lookupFeedback != null) ...[
              const SizedBox(height: 6),
              Text(
                _lookupFeedback!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.inkSecondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _LightFieldLabel('Dosage Note'),
            const SizedBox(height: 6),
            TextField(
              controller: _dosageController,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.inkPrimary,
              ),
              decoration: _porcelainInputDecoration('e.g., 1 tab after breakfast'),
            ),
            const SizedBox(height: 12),
            _LightFieldLabel("Why It's Used"),
            const SizedBox(height: 6),
            TextField(
              controller: _purposeController,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.inkPrimary,
              ),
              decoration: _porcelainInputDecoration(
                'Optional purpose (auto-filled or offline note)',
              ),
            ),
            const SizedBox(height: 12),
            _LightFieldLabel('When & How to Take'),
            const SizedBox(height: 6),
            TextField(
              controller: _usageController,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.inkPrimary,
              ),
              decoration: _porcelainInputDecoration(
                'Optional usage instructions',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StepperTile(
                    label: 'Pending Qty',
                    value: _pendingQuantity,
                    minValue: 0,
                    onChanged: (val) => setState(() => _pendingQuantity = val),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StepperTile(
                    label: 'Per Intake',
                    value: _dosePerIntake,
                    minValue: 1,
                    onChanged: (val) => setState(() => _dosePerIntake = val),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StepperTile(
                    label: 'Low Alert',
                    value: _lowStockThreshold,
                    minValue: 0,
                    onChanged: (val) =>
                        setState(() => _lowStockThreshold = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _LightFieldLabel('Daily Reminder Times'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < _timeSlots.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.violetTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.violetBorder,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          TabletScheduleRow.formatClock12h(
                            _timeSlots[i].hour,
                            _timeSlots[i].minute,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricViolet,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (_timeSlots.length > 1) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _hasEditedSlots = true;
                                _timeSlots = List.of(_timeSlots)..removeAt(i);
                              });
                            },
                            child: const Icon(
                              CupertinoIcons.xmark_circle_fill,
                              size: 16,
                              color: AppColors.electricViolet,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                GestureDetector(
                  onTap: _pickAndAddTimeSlot,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.porcelainSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.hairlineBorder,
                        width: 1.0,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.plus,
                          size: 14,
                          color: AppColors.electricViolet,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Add Time',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.electricViolet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.studioCrimson,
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
                onPressed: _isSaving ? null : _save,
                child: Text(
                  _isEditing ? 'Save Changes' : 'Save Tablet',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.studioCrimson,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSaving ? null : _deleteTablet,
                  child: const Text(
                    'Delete Tablet',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LightFieldLabel extends StatelessWidget {
  const _LightFieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.inkSecondary,
      ),
    );
  }
}

InputDecoration _porcelainInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.inkMuted, fontSize: 14),
    filled: true,
    fillColor: AppColors.porcelainSurface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.hairlineBorder, width: 1.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.electricViolet, width: 1.4),
    ),
  );
}

class _StepperTile extends StatelessWidget {
  const _StepperTile({
    required this.label,
    required this.value,
    required this.minValue,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int minValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.porcelainSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairlineBorder, width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniStepperButton(
                icon: CupertinoIcons.minus,
                onTap: value > minValue
                    ? () {
                        HapticFeedback.selectionClick();
                        onChanged(value - 1);
                      }
                    : null,
              ),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              _MiniStepperButton(
                icon: CupertinoIcons.plus,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(value + 1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStepperButton extends StatelessWidget {
  const _MiniStepperButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: onTap != null ? AppColors.pureWhite : AppColors.softSlateFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.hairlineBorder, width: 1.0),
        ),
        child: Icon(
          icon,
          size: 14,
          color: onTap != null ? AppColors.inkPrimary : AppColors.inkMuted,
        ),
      ),
    );
  }
}
