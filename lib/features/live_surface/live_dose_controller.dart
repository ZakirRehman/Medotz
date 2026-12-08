import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/notifications/notification_service.dart';

/// Immutable UI & notification state for the pinned `● Live` surface.
class LiveDoseState {
  const LiveDoseState({
    this.isLivePinned = false,
    this.activeParentId,
  });

  final bool isLivePinned;
  final int? activeParentId;

  LiveDoseState copyWith({
    bool? isLivePinned,
    int? activeParentId,
  }) {
    return LiveDoseState(
      isLivePinned: isLivePinned ?? this.isLivePinned,
      activeParentId: activeParentId ?? this.activeParentId,
    );
  }
}

/// Manages pinned `● Live` lock-screen notification updates (`880001`).
class LiveDoseController extends Notifier<LiveDoseState> {
  @override
  LiveDoseState build() => const LiveDoseState();

  ScheduledTabletItem? _earliestPending(List<ScheduledTabletItem> items) {
    final List<ScheduledTabletItem> pending =
        items.where((item) => !item.givenToday).toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) {
      final int timeA = a.schedule.hour * 60 + a.schedule.minute;
      final int timeB = b.schedule.hour * 60 + b.schedule.minute;
      if (timeA != timeB) return timeA.compareTo(timeB);
      return a.schedule.id.compareTo(b.schedule.id);
    });
    return pending.first;
  }

  /// Toggles pinned live mode and updates or cancels notification `880001`.
  Future<void> toggleLivePinned({
    required Parent activeParent,
    required List<ScheduledTabletItem> items,
  }) async {
    final bool nextPinned = !state.isLivePinned;
    state = state.copyWith(
      isLivePinned: nextPinned,
      activeParentId: activeParent.id,
    );

    final ScheduledTabletItem? nextDose = _earliestPending(items);
    await NotificationService.instance.setPinnedLiveNextDose(
      enabled: nextPinned,
      parentName: activeParent.name,
      nextDose: nextDose,
    );
  }

  /// Syncs active parent context and refreshes `880001` while live mode is on.
  Future<void> syncActiveParent({
    required Parent activeParent,
    required List<ScheduledTabletItem> items,
  }) async {
    state = state.copyWith(activeParentId: activeParent.id);
    if (!state.isLivePinned) return;

    final ScheduledTabletItem? nextDose = _earliestPending(items);
    await NotificationService.instance.setPinnedLiveNextDose(
      enabled: true,
      parentName: activeParent.name,
      nextDose: nextDose,
    );
  }
}

final liveDoseControllerProvider =
    NotifierProvider<LiveDoseController, LiveDoseState>(
  LiveDoseController.new,
);
