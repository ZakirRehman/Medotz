---
trigger: always_on
---

# Medotz Engineering Rules (`package:medots`)

1. **Identity:** App display name is `Medotz`. Dart package name is `medots` (`package:medots/...`). Android Application ID and iOS Bundle ID are `com.alldotstudios.medotz`. Never rename the root folder or `medots.iml`.
2. **Strict Pure-White Light Theme ONLY:** Enforce `ThemeMode.light` everywhere. Never use `ThemeData.dark()`, `Brightness.dark`, `CupertinoThemeData(brightness: Brightness.dark)`, `#0E1324`, or dark card surfaces. Maintain the 80/20 Pure White (`#FFFFFF` / `#F8F9FC`) to semantic accent (`#8A38D9` Electric Violet, `#EC72F7` Orchid Magenta, `#B45309`/`#FEF3C7` Warm Amber, `#E12222`/`#FEE2E2` Studio Crimson) ratio.
3. **Glass Performance:** Apply `BackdropFilter` only to `WhiteGlassCard`, modal sheets, and the 2-button floating bottom dock (`+ Add Tablet` and `Quick Edit`). Never place `BackdropFilter` inside scrolling `ListView` items.
4. **Offline-First & Zero Voice/Cloud:** Use `drift`, `flutter_riverpod`, and `flutter_local_notifications` strictly offline. Zero backend servers, zero cloud accounts, and zero voice entry, speech-to-text, or microphone permissions.
5. **Atomic Inventory & Deterministic Reset:** Execute all dose check-offs, same-day undos, restocks, and extra doses inside `db.transaction(...)` with `0` clamping. Resolve `givenToday` dynamically via `DoseLogs` using local `YYYY-MM-DD` `dateKey` (`UNIQUE(scheduleId, dateKey)`). Never decrement stock when a notification fires—only on user confirmation.
6. **Non-Colliding Notification IDs:**
   - `1..499999`: Daily dose schedules (`DoseSchedules.id`)
   - `500001..879999`: Refill alerts (`500000 + Tablets.id`)
   - `880001`: Pinned `● Live` next-dose notification
7. **Verification Gate:** Implement one phase at a time and pause for review. Before finishing any phase, pass `flutter analyze --no-fatal-infos` (zero warnings/errors) and `flutter test -r expanded` (100% pass).
