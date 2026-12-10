import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:medots/features/deck/backup_restore_sheet.dart';
import 'package:medots/features/deck/parent_profile_sheet.dart';
import 'package:medots/features/deck/week_calendar_strip.dart';
import 'package:medots/features/live_surface/live_dose_controller.dart';
import 'package:medots/features/restock/extra_dose_dialog.dart';
import 'package:medots/features/restock/restock_sheet.dart';
import 'package:medots/features/tablets/add_edit_tablet_sheet.dart';
import 'package:medots/features/tablets/medicine_info_sheet.dart';
import 'package:medots/features/tablets/tablet_schedule_row.dart';

/// Currently selected calendar day driving the schedule view.
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Streams all parent profiles ordered by sortOrder.
final parentsStreamProvider = StreamProvider<List<Parent>>((ref) {
  return ref.watch(databaseProvider).watchParents();
});

/// Streams active scheduled tablet rows for a given parent ID and selected date.
final parentScheduleProvider =
    StreamProvider.family<List<ScheduledTabletItem>, int>((ref, parentId) {
  final DateTime selectedDate = ref.watch(selectedDateProvider);
  final String dateKey = AppDatabase.todayKey(selectedDate);
  return ref.watch(databaseProvider).watchParentSchedule(
        parentId,
        dateKey: dateKey,
      );
});

/// Caregiver home screen featuring the fanned parent card deck and floating dock.
class ParentDeckScreen extends ConsumerStatefulWidget {
  const ParentDeckScreen({super.key});

  @override
  ConsumerState<ParentDeckScreen> createState() => _ParentDeckScreenState();
}

class _ParentDeckScreenState extends ConsumerState<ParentDeckScreen> {
  late final PageController _deckController;
  int _activeIndex = 0;
  bool _isQuickEditMode = false;

  @override
  void initState() {
    super.initState();
    _deckController = PageController(viewportFraction: 0.89);
  }

  @override
  void dispose() {
    _deckController.dispose();
    super.dispose();
  }

  Future<void> _openMonthPicker(DateTime current) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: const ColorScheme.light(
              primary: AppColors.electricViolet,
              onPrimary: AppColors.pureWhite,
              surface: AppColors.pureWhite,
              onSurface: AppColors.inkPrimary,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.pureWhite,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      HapticFeedback.selectionClick();
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  Future<void> _showCupertinoTimePicker(
    Parent parent,
    ScheduledTabletItem item,
  ) async {
    final DateTime now = DateTime.now();
    DateTime selected = DateTime(
      now.year,
      now.month,
      now.day,
      item.schedule.hour,
      item.schedule.minute,
    );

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
                        onPressed: () async {
                          HapticFeedback.mediumImpact();
                          await ref
                              .read(databaseProvider)
                              .updateScheduleTime(
                                scheduleId: item.schedule.id,
                                hour: selected.hour,
                                minute: selected.minute,
                              );
                          await NotificationService.instance.scheduleDailyDose(
                            scheduleId: item.schedule.id,
                            parentName: parent.name,
                            tablet: item.tablet,
                            hour: selected.hour,
                            minute: selected.minute,
                          );
                          if (popupContext.mounted) {
                            Navigator.of(popupContext).pop();
                          }
                        },
                        child: const Text(
                          'Save Time',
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

  @override
  Widget build(BuildContext context) {
    final parentsAsync = ref.watch(parentsStreamProvider);
    final LiveDoseState liveState = ref.watch(liveDoseControllerProvider);
    final DateTime selectedDate = ref.watch(selectedDateProvider);

    return PureWhiteScaffold(
      body: parentsAsync.when(
        data: (parents) {
          final int safeIndex =
              parents.isEmpty ? 0 : _activeIndex.clamp(0, parents.length - 1);

          if (parents.isNotEmpty) {
            final Parent activeParent = parents[safeIndex];
            ref.listen<AsyncValue<List<ScheduledTabletItem>>>(
              parentScheduleProvider(activeParent.id),
              (previous, next) {
                final List<ScheduledTabletItem>? items = next.asData?.value;
                if (items != null) {
                  ref
                      .read(liveDoseControllerProvider.notifier)
                      .syncActiveParent(
                        activeParent: activeParent,
                        items: items,
                      );
                }
              },
            );
          }

          return Column(
            children: [
              _DeckHeaderBar(
                profileCount: parents.length,
                isLivePinned: liveState.isLivePinned,
                onManageParents: () => ParentProfileSheet.show(context),
                onToggleLive: () {
                  HapticFeedback.selectionClick();
                  if (parents.isEmpty) return;
                  final Parent activeParent = parents[safeIndex];
                  final List<ScheduledTabletItem> activeItems = ref
                          .read(parentScheduleProvider(activeParent.id))
                          .asData
                          ?.value ??
                      const [];
                  ref
                      .read(liveDoseControllerProvider.notifier)
                      .toggleLivePinned(
                        activeParent: activeParent,
                        items: activeItems,
                      );
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: WeekCalendarStrip(
                  selectedDate: selectedDate,
                  onSelectDate: (date) {
                    ref.read(selectedDateProvider.notifier).state = date;
                  },
                  onOpenMonthPicker: () => _openMonthPicker(selectedDate),
                ),
              ),
              Expanded(
                child: parents.isEmpty
                    ? const _EmptyDeckPlaceholder()
                    : PageView.builder(
                        controller: _deckController,
                        itemCount: parents.length,
                        padEnds: true,
                        onPageChanged: (index) {
                          setState(() => _activeIndex = index);
                          final Parent activeParent = parents[index];
                          final List<ScheduledTabletItem> activeItems = ref
                                  .read(
                                    parentScheduleProvider(activeParent.id),
                                  )
                                  .asData
                                  ?.value ??
                              const [];
                          ref
                              .read(liveDoseControllerProvider.notifier)
                              .syncActiveParent(
                                activeParent: activeParent,
                                items: activeItems,
                              );
                        },
                        itemBuilder: (context, index) {
                          final Parent parent = parents[index];
                          final bool isActive = index == safeIndex;
                          final double scale = isActive ? 1.0 : 0.94;
                          final double rotation = isActive
                              ? 0.0
                              : (index < safeIndex ? -0.022 : 0.022);

                          return Padding(
                            padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
                            child: GestureDetector(
                              onTap: isActive
                                  ? null
                                  : () {
                                      HapticFeedback.selectionClick();
                                      _deckController.animateToPage(
                                        index,
                                        duration: const Duration(
                                          milliseconds: 280,
                                        ),
                                        curve: Curves.easeOutCubic,
                                      );
                                    },
                              child: AnimatedScale(
                                scale: scale,
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(end: rotation),
                                  duration: const Duration(
                                    milliseconds: 260,
                                  ),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, angle, child) {
                                    return Transform.rotate(
                                      angle: angle,
                                      child: child,
                                    );
                                  },
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      if (isActive)
                                        Positioned(
                                          left: 0,
                                          right: 0,
                                          top: 8,
                                          bottom: -8,
                                          child: Transform.scale(
                                            scale: 0.95,
                                            alignment: Alignment.bottomCenter,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColors.porcelainSurface,
                                                borderRadius:
                                                    BorderRadius.circular(26),
                                                border: Border.all(
                                                  color:
                                                      AppColors.hairlineBorder,
                                                  width: 1.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      SizedBox.expand(
                                        child: WhiteGlassCard(
                                          borderColor: isActive
                                              ? AppColors.violetBorder
                                              : AppColors.hairlineBorder,
                                          child: _ParentScheduleCard(
                                            parent: parent,
                                            selectedDate: selectedDate,
                                            isQuickEditMode: _isQuickEditMode,
                                            onTapBackupMenu: () =>
                                                BackupRestoreSheet.show(
                                              context,
                                            ),
                                            onTapRestock: (tablet) =>
                                                RestockSheet.show(
                                              context,
                                              tablet: tablet,
                                            ),
                                            onTapTime: (item) =>
                                                _showCupertinoTimePicker(
                                              parent,
                                              item,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
                  child: _FloatingActionDock(
                    isQuickEditMode: _isQuickEditMode,
                    onAddTablet: () {
                      if (parents.isEmpty) {
                        ParentProfileSheet.show(context);
                        return;
                      }
                      AddEditTabletSheet.show(
                        context,
                        parentId: parents[safeIndex].id,
                      );
                    },
                    onToggleQuickEdit: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isQuickEditMode = !_isQuickEditMode);
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.electricViolet),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: WhiteGlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.studioCrimson,
              child: Text(
                'Unable to load profiles: $error',
                style: const TextStyle(color: AppColors.studioCrimson),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeckHeaderBar extends StatelessWidget {
  const _DeckHeaderBar({
    required this.profileCount,
    required this.isLivePinned,
    required this.onManageParents,
    required this.onToggleLive,
  });

  final int profileCount;
  final bool isLivePinned;
  final VoidCallback onManageParents;
  final VoidCallback onToggleLive;

  @override
  Widget build(BuildContext context) {
    final String profileLabel =
        '$profileCount ${profileCount == 1 ? 'profile' : 'profiles'}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.hairlineBorder,
                      width: 1.0,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      'assets/MedotzLogo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Semantics(
                    button: true,
                    label: '$profileLabel, manage profiles',
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onManageParents,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Center(
                          widthFactor: 1.0,
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.porcelainSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.hairlineBorder,
                                width: 1.0,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profileLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkSecondary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Manage parent profiles',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onManageParents,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.porcelainSurface,
                      border: Border.all(
                        color: AppColors.hairlineBorder,
                        width: 1.0,
                      ),
                    ),
                    child: const Icon(
                      CupertinoIcons.person_2,
                      size: 18,
                      color: AppColors.inkPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            toggled: isLivePinned,
            label: isLivePinned ? 'Live card active' : 'Pin live dose card',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleLive,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isLivePinned
                          ? AppColors.violetTint
                          : AppColors.porcelainSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isLivePinned
                            ? AppColors.electricViolet
                            : AppColors.hairlineBorder,
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      isLivePinned ? '● Live On' : '○ Go Live',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isLivePinned ? FontWeight.w700 : FontWeight.w600,
                        height: 1.0,
                        color: isLivePinned
                            ? AppColors.electricViolet
                            : AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParentScheduleCard extends ConsumerWidget {
  const _ParentScheduleCard({
    required this.parent,
    required this.selectedDate,
    required this.isQuickEditMode,
    required this.onTapBackupMenu,
    required this.onTapRestock,
    required this.onTapTime,
  });

  final Parent parent;
  final DateTime selectedDate;
  final bool isQuickEditMode;
  final VoidCallback onTapBackupMenu;
  final ValueChanged<Tablet> onTapRestock;
  final Future<void> Function(ScheduledTabletItem item) onTapTime;

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  bool get _isViewingOtherDate {
    final DateTime now = DateTime.now();
    return selectedDate.year != now.year ||
        selectedDate.month != now.month ||
        selectedDate.day != now.day;
  }

  Future<void> _handleInventoryOutcome(
    BuildContext context,
    DoseToggleOutcome outcome,
  ) async {
    await NotificationService.instance.handleStockTransitionAlert(
      parentName: parent.name,
      outcome: outcome,
    );
    if (outcome.stockTier == StockTier.finished && context.mounted) {
      final ScaffoldMessengerState? messenger =
          ScaffoldMessenger.maybeOf(context);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.pureWhite,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.studioCrimson),
          ),
          content: Text(
            '${outcome.tablet.tabletName} is finished! Time to buy a new strip.',
            style: const TextStyle(
              color: AppColors.studioCrimson,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeleteTablet(
    BuildContext context,
    WidgetRef ref,
    Tablet tablet,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.hairlineBorder),
          ),
          title: Text(
            'Delete ${tablet.tabletName}?',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.inkPrimary,
            ),
          ),
          content: const Text(
            'This removes the medicine, its reminder slots, and intake history.',
            style: TextStyle(fontSize: 14, color: AppColors.inkSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.inkSecondary),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.studioCrimson,
                foregroundColor: AppColors.pureWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final AppDatabase db = ref.read(databaseProvider);
      final List<DoseSchedule> schedules =
          await db.getSchedulesForTablet(tablet.id);
      await db.deleteTablet(tablet.id);
      for (final DoseSchedule schedule in schedules) {
        await NotificationService.instance.cancelSchedule(schedule.id);
      }
      await NotificationService.instance.cancelRefillAlert(tablet.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(parentScheduleProvider(parent.id));
    final List<ScheduledTabletItem> items = scheduleAsync.asData?.value ?? [];
    final int givenCount = items.where((item) => item.givenToday).length;
    final String initial =
        parent.name.isNotEmpty ? parent.name[0].toUpperCase() : '?';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.violetTint,
                  border: Border.all(
                    color: AppColors.violetBorder,
                    width: 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.electricViolet,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      parent.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                        letterSpacing: -0.4,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${parent.relationLabel} • $givenCount of ${items.length} given today',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    if (_isViewingOtherDate) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.violetTint,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.violetBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          'Viewing ${_shortMonths[selectedDate.month - 1]} ${selectedDate.day}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.electricViolet,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Backup and profile options',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTapBackupMenu,
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Icon(
                        CupertinoIcons.ellipsis_circle,
                        size: 22,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.subtleDivider),
        Expanded(
          child: scheduleAsync.when(
            data: (rows) {
              if (rows.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          CupertinoIcons.capsule,
                          size: 36,
                          color: AppColors.inkMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No tablets scheduled for ${parent.name}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap + Add Tablet below',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final List<String> finishedNames = [];
              for (final ScheduledTabletItem item in rows) {
                if (item.stockTier == StockTier.finished &&
                    !finishedNames.contains(item.tablet.tabletName)) {
                  finishedNames.add(item.tablet.tabletName);
                }
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (finishedNames.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crimsonTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.studioCrimson,
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            CupertinoIcons.exclamationmark_circle_fill,
                            size: 16,
                            color: AppColors.studioCrimson,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${finishedNames.join(', ')} finished — Buy a new strip & tap + Restock',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.studioCrimson,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final ScheduledTabletItem item = rows[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == rows.length - 1 ? 0 : 10,
                          ),
                          child: TabletScheduleRow(
                            key: ValueKey<int>(item.schedule.id),
                            item: item,
                            isQuickEditMode: isQuickEditMode,
                            onTapDetails: () => MedicineInfoSheet.show(
                              context,
                              tablet: item.tablet,
                            ),
                            onToggleGiven: () async {
                              final DoseToggleOutcome outcome = await ref
                                  .read(databaseProvider)
                                  .toggleDoseGiven(
                                    scheduleId: item.schedule.id,
                                    atTime: selectedDate,
                                  );
                              if (context.mounted) {
                                await _handleInventoryOutcome(context, outcome);
                              }
                            },
                            onTapTime: () => onTapTime(item),
                            onTapRestock: () => onTapRestock(item.tablet),
                            onAdjustStock: (delta) async {
                              final DoseToggleOutcome outcome = await ref
                                  .read(databaseProvider)
                                  .adjustStockDelta(
                                    tabletId: item.tablet.id,
                                    delta: delta,
                                  );
                              if (context.mounted) {
                                await _handleInventoryOutcome(context, outcome);
                              }
                            },
                            onTapExtraDose: () => ExtraDoseDialog.show(
                              context,
                              tablet: item.tablet,
                            ),
                            onTapEdit: () => AddEditTabletSheet.show(
                              context,
                              parentId: parent.id,
                              existingItem: item,
                            ),
                            onTapDelete: () =>
                                _confirmDeleteTablet(context, ref, item.tablet),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.electricViolet),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Failed to load schedule: $error',
                  style: const TextStyle(color: AppColors.studioCrimson),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingActionDock extends StatelessWidget {
  const _FloatingActionDock({
    required this.isQuickEditMode,
    required this.onAddTablet,
    required this.onToggleQuickEdit,
  });

  final bool isQuickEditMode;
  final VoidCallback onAddTablet;
  final VoidCallback onToggleQuickEdit;

  @override
  Widget build(BuildContext context) {
    return WhiteGlassCard(
      borderRadius: BorderRadius.circular(30),
      surfaceAlpha: 0.94,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Semantics(
                button: true,
                label: 'Add Tablet',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAddTablet,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.electricViolet,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.plus,
                          size: 16,
                          color: AppColors.pureWhite,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Add Tablet',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.pureWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Semantics(
                button: true,
                toggled: isQuickEditMode,
                label: 'Quick Edit',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleQuickEdit,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 44,
                    decoration: BoxDecoration(
                      color: isQuickEditMode
                          ? AppColors.violetTint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Quick Edit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isQuickEditMode
                            ? AppColors.electricViolet
                            : AppColors.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
  }
}

class _EmptyDeckPlaceholder extends StatelessWidget {
  const _EmptyDeckPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: WhiteGlassCard(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.person_2,
                size: 36,
                color: AppColors.inkMuted,
              ),
              SizedBox(height: 12),
              Text(
                'No parent profiles yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
