# Product Requirements Document (PRD) — Medotz

- **Document ID:** PRD-MEDOTZ-001
- **Status:** Approved for Engineering
- **Product Name:** Medotz
- **Package / Bundle ID:** `com.alldotstudios.medotz`
- **Studio:** AllDotStudios
- **Target Platforms:** Android (`minSdk 24`, `compileSdk 36`, `targetSdk 36`) and iOS (`iOS 15.0+`, Xcode 26 / iOS 26 SDK)
- **Domain Reference:** Inspired by `Futsch1/medTimer` offline inventory/reminder reliability, redesigned in the AllDotStudios Glass UI

---

## 1. Executive Summary & Problem Statement

### 1.1 Problem Statement
Family caregivers managing daily medications for aging parents face two compounding problems with existing mobile tools:
1. **UI Friction & Clutter:** Existing open-source medication trackers (such as `medTimer`) expose dense clinical forms and fragmented sub-menus that slow down daily check-offs and intimidate non-technical users.
2. **Disconnected Stock Tracking:** Basic alarm apps remind users to give a pill but do not track remaining tablet counts in the strip or box, resulting in unexpected empty strips late at night or missed doses while waiting for a pharmacy refill.

### 1.2 Product Vision
**Medotz** is an offline-first, zero-account caregiver medication and tablet inventory application. It pairs a high-craft **80/20 Pure-White & Electric Violet frosted-glass interface (`ThemeMode.light` only)** (featuring a fanned playing-card deck for switching between parents) with an **atomic SQLite inventory engine** that deducts tablets upon confirmation, resets daily schedules at midnight, and fires refill notifications before and immediately when strips run out.

### 1.3 Product Goals
- **G1 — Sub-3-Second Daily Check-Off:** Allow a caregiver to open Medotz (or tap a lock-screen notification) and mark a parent's scheduled tablet as given in a single tap.
- **G2 — Accurate Tablet Countdown:** Maintain an exact count of remaining tablets per medicine, supporting multi-tablet doses, same-day undo, ad-hoc extra doses, and one-tap strip restocking.
- **G3 — Proactive Refill Prevention:** Notify caregivers both when stock crosses a configurable low-stock threshold and immediately when the final tablet is consumed.
- **G4 — Complete Offline Privacy:** Store all parent profiles, schedules, intake logs, and JSON backups locally on the device with zero mandatory cloud accounts or telemetry.

### 1.4 Non-Goals (Out of Scope for v1.0)
- Cloud user authentication, multi-device real-time account sync, or backend servers.
- Clinical drug-interaction databases, barcode pharmacy lookup, or prescription e-ordering.
- Telehealth messaging or third-party wearable companion apps.

---

## 2. Target Audience & User Personas

| Persona | Profile | Primary Needs | Key Medotz Workflows |
| :--- | :--- | :--- | :--- |
| **Primary Family Caregiver** *(Primary Persona)* | Adult son or daughter (ages 20–45) managing 3–8 daily medicines for both Mom and Dad alongside work or university. | Fast switching between parents, reliable lock-screen reminders, clear visibility into which strips need buying before they run out. | Swiping the fanned parent deck, tapping `Mark Given` on notifications, using `+ Restock` presets (`+10`, `+20`, `+30`). |
| **Self-Managing Senior Parent** *(Secondary Persona)* | Older adult (ages 55–80) managing their own morning and evening tablets. | High-contrast legible typography, unmistakable `0 left • Buy New` alerts, simple time adjustments without nested settings. | Tapping the round dose checkbox, adjusting schedule times via the rolling wheel picker. |
| **Multi-Caregiver Household** *(Edge Persona)* | Siblings sharing care responsibilities who occasionally transfer schedules between phones. | Local export/import of medicine lists and stock counts without creating online accounts. | Exporting and restoring `medotz_backup_*.json` snapshots. |

---

## 3. User Stories & Acceptance Criteria

### Epic 1: Multi-Parent Fanned Profile Deck
- **US-1.1:** As a caregiver, I want separate profile cards for each parent (*Mom*, *Dad*) arranged as a fanned deck so I can switch between them with a horizontal swipe or tap.
  - **Acceptance Criteria:**
    - Active card renders at `1.0` scale and `0.0 rad` rotation; adjacent cards peek on the left/right edges at `0.94` scale and `±0.025 rad` tilt.
    - Caregivers can add, rename, or reorder parent profiles via a frosted-glass modal sheet.

### Epic 2: Tablet & Multi-Slot Schedule Management
- **US-2.1:** As a caregiver, I want to add a tablet with its name, dosage instruction, current stock count, tablets per intake, low-stock threshold, and one or more daily reminder times.
  - **Acceptance Criteria:**
    - Saving creates a `Tablets` record and one or more `DoseSchedules` records in SQLite and schedules corresponding OS notifications.
    - Tapping any row's time pill (`08:30 AM`) opens a Pure White `CupertinoDatePicker` rolling time wheel and reschedules the OS alarm on save.

### Epic 3: Atomic Dose Check-Off, Undo & Daily Reset
- **US-3.1:** As a caregiver, I want tapping a dose's round checkbox to mark it given for today, subtract `dosePerIntake` from `pendingQuantity`, and move the row to the bottom of the card.
  - **Acceptance Criteria:**
    - `pendingQuantity` decrements atomically inside a Drift transaction and clamps at `0`.
    - Completed rows display a filled Electric Violet checkbox, strikethrough tablet title, `56%` opacity, and animate below uncompleted rows.
    - Tapping a checked row again on the same calendar day deletes today's `DoseLogs` entry and restores `dosePerIntake` back to `pendingQuantity`.
    - When the local clock passes `00:00`, all `givenToday` flags reset to `false` automatically while preserving `pendingQuantity`.

### Epic 4: Three-Tier Stock & Refill Alerts
- **US-4.1:** As a caregiver, I want visual and notification alerts when tablets run low or finish so I can buy replacements on time.
  - **Acceptance Criteria:**
    - **Normal (`pendingQuantity > lowStockThreshold`):** Soft slate badge (`14 left` on `#F1F5F9`) and `1.0px` hairline row border (`#E2E8F0`).
    - **Low Stock (`1 <= pendingQuantity <= lowStockThreshold`):** Badge switches to Warm Amber (`#B45309` text on `#FEF3C7` fill with `#FDE68A` border, `3 left • Low`) and schedules a `09:00 AM` morning refill reminder.
    - **Finished (`pendingQuantity == 0`):** Row border switches to Studio Crimson (`#E12222`), badge reads `0 left • Buy New` on `#FEE2E2` fill, an immediate high-priority notification fires, and the checkbox swaps to a `+ Restock` button.
    - Tapping `+ Restock` opens quick strip presets (`+10`, `+20`, `+30` tabs) plus custom numeric entry, updates `pendingQuantity`, and cancels pending refill notifications.

### Epic 5: Lock-Screen Actions & Pinned Live Surface
- **US-5.1:** As a caregiver, I want to mark a dose given directly from the lock-screen notification and optionally pin a live next-dose card.
  - **Acceptance Criteria:**
    - Scheduled dose notifications include an inline `Mark Given` button that updates SQLite in a background isolate and triggers low/empty stock alerts without launching the full UI.
    - Toggling `Go Live` in the header pins a persistent lock-screen notification (`● LIVE • Next: Mom (08:30)`) that updates dynamically as doses are checked off or edited.

### Epic 6: Ad-Hoc Extra Doses & Offline Backup
- **US-6.1:** As a caregiver, I want to log an extra unscheduled dose (e.g., an extra fever tablet) and back up all schedules to a local JSON file.
  - **Acceptance Criteria:**
    - `Quick Edit` mode exposes a `+ Extra Dose` action that deducts `dosePerIntake` without altering scheduled `DoseLogs`.
    - Export produces a portable `medotz_backup_<timestamp>.json` file; Restore replaces database tables transactionally and reschedules all active alarms.

---

## 4. Design System & UX Specifications (AllDotStudios Pure-White Light UI)

### 4.1 Color Tokens (`lib/core/theme/app_colors.dart`)

| Token Name | Hex / RGBA | Usage |
| :--- | :--- | :--- |
| `pureWhite` | `#FFFFFF` | Primary full-screen canvas, active parent card surface, modal sheets (`ThemeMode.light` only) |
| `porcelainSurface` | `#F8F9FC` | Secondary recessed surfaces, inactive row backgrounds, input fields |
| `softSlateFill` | `#F1F5F9` | Normal stock pill background (`14 left`), unselected chip fills |
| `hairlineBorder` | `#E2E8F0` | Default `1.0px` card, row, and dock hairline borders |
| `inkPrimary` | `#0F172A` | Primary headings, parent names, tablet names, active stock numbers |
| `inkSecondary` | `#475569` | Dosage notes, relation labels, subtitles |
| `inkMuted` | `#94A3B8` | Completed (`givenToday == true`) strikethrough titles, placeholders |
| `electricViolet` | `#8A38D9` | Primary brand accent, checked dose circle, time pill text, live dot |
| `violetTint` | `#F3E8FF` | Soft lavender fill for time pills (`08:30 AM`), active deck halo |
| `orchidMagenta` | `#EC72F7` | Subtle gradient accent on active card rims and live-surface indicator |
| `amberText` / `amberTint` | `#B45309` / `#FEF3C7` | Low-stock badge text and fill (`3 left • Low`) |
| `studioCrimson` / `crimsonTint` | `#E12222` / `#FEE2E2` | Finished (`0 left • Buy New`) row border, `+ Restock` action button, delete actions |
| `ambientShadow` | `Color(0x0F0F172A)` | Soft diffused elevation shadow |

### 4.2 Frosted-Glass Surface & Performance Rules
- **Reusable `WhiteGlassCard`:** Wraps `ClipRRect(borderRadius: BorderRadius.circular(26))` around a single hoisted `BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16))` with a translucent white fill, `1.0px` `#E2E8F0` hairline border, and soft ambient shadow (`Color(0x0F0F172A)`).
- **Floating Bottom Dock:** Capsule `WhiteGlassCard` (`borderRadius: 30`) with strictly two actions: `+ Add Tablet` and `Quick Edit` (no voice/microphone button).
- **Scroll Performance Guardrail:** Apply `BackdropFilter` exclusively to container cards (`WhiteGlassCard`), bottom sheets, and the floating dock—never inside scrolling `ListView` items.

---

## 5. Technical Architecture & Non-Functional Requirements

### 5.1 Database Schema (`medotz.sqlite` via Drift)
- **`Parents`:** `id` (PK), `name` (`1..40` chars), `relationLabel`, `sortOrder`.
- **`Tablets`:** `id` (PK), `parentId` (FK -> `Parents.id` cascade), `tabletName` (`1..80` chars), `dosageNote`, `pendingQuantity` (default `10`), `dosePerIntake` (default `1`), `lowStockThreshold` (default `5`).
- **`DoseSchedules`:** `id` (PK, doubles as OS notification ID), `tabletId` (FK -> `Tablets.id` cascade), `hour` (`0..23`), `minute` (`0..59`), `isActive` (bool).
- **`DoseLogs`:** `id` (PK), `scheduleId` (FK -> `DoseSchedules.id` cascade), `dateKey` (`YYYY-MM-DD`), `takenAt` (`DateTime`), with `UNIQUE(scheduleId, dateKey)`.

### 5.2 Notification ID Allocation & Scheduling Rules
- **Daily Dose Alarms (`medotz_daily_doses`):** IDs `1..499999` (`DoseSchedules.id`), repeating daily via `DateTimeComponents.time`.
- **Refill Alerts (`medotz_refill_alerts`):** IDs `500000 + Tablets.id` (`500001..879999`) to avoid colliding with daily dose IDs.
- **Pinned Live Surface (`medotz_live_next_dose`):** Fixed ID `880001` (`ongoing: true`, `onlyAlertOnce: true`).

### 5.3 Cross-Platform Release Hardening Requirements
- **Android (`compileSdk 36`, `targetSdk 36`, `minSdk 24`):**
  - `packaging { jniLibs { useLegacyPackaging = true } }` and `android:extractNativeLibs="true"` for reliable `libsqlite3.so` extraction.
  - `isMinifyEnabled = false` and `isShrinkResources = false` in `release` (or explicit R8 keep rules for Drift and `flutter_local_notifications`).
  - `MainActivity.kt` invokes `super.onCreate(savedInstanceState)` first before accessing `window` or `intent`, wraps edge-to-edge setup in `try / catch (t: Throwable)`, and uses `ContextCompat.RECEIVER_NOT_EXPORTED` for dynamic receivers.
  - Boot recovery receivers (`ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`) declared in `AndroidManifest.xml`.
- **iOS (`iOS 15.0+`, Xcode 26 / iOS 26 SDK):**
  - `ios/Runner/PrivacyInfo.xcprivacy` declaring `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`) and `NSPrivacyAccessedAPICategoryFileTimestamp` (`C617.1`).
  - Live Activity / WidgetKit bridges wrapped in `try / catch` platform channels so sideloaded builds run cleanly without extension targets.
- **Non-Fatal Dart Startup (`lib/main.dart`):**
  - `FlutterError.onError` and `PlatformDispatcher.instance.onError` installed prior to async initialization, with database seeding and notification setup isolated in `try / catch` blocks.

---

## 6. Edge Cases & Failure Mode Handling

| Edge Case / Failure Scenario | Expected System Behavior |
| :--- | :--- |
| **Android 14+ Exact Alarm Permission Denied** | `NotificationService` checks `canScheduleExactNotifications()` and falls back gracefully to `AndroidScheduleMode.inexactAllowWhileIdle` without crashing or blocking startup. |
| **Device Reboot** | `ScheduledNotificationBootReceiver` restores scheduled daily reminders upon `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`. |
| **Tapping `Mark Given` on Notification After Already Checking in App** | `UNIQUE(scheduleId, dateKey)` and `toggleDoseGiven(..., forceGiven: true)` treat duplicate confirmation as an idempotent no-op so `pendingQuantity` is not double-subtracted. |
| **Stock Lower Than `dosePerIntake`** | Subtracting `dosePerIntake` clamps `pendingQuantity` at `0` (`clamp(0, 100000)`) and triggers the `Finished` state immediately. |
| **Timezone or Daylight Saving Shift** | Schedules store wall-clock `(hour, minute)` and resolve local IANA timezone via `flutter_timezone` (with `tz.UTC` fallback) when scheduling `tz.TZDateTime`. |
| **All Doses Completed While `● Live` Mode Is Active** | `LiveDoseController` detects zero remaining `!givenToday` items for the active parent and cancels pinned notification `880001`. |

---

## 7. Phase-by-Phase Implementation Roadmap

### Phase 1: Project Scaffolding, Pure-White Design System & Core Database
- **Objective:** Establish the `medots` package (`com.alldotstudios.medotz`), release hardening configurations, AllDotStudios Pure-White Glass UI primitives, and the core Drift schema.
- **Deliverables:**
  - `pubspec.yaml`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `MainActivity.kt`, and `ios/Runner/PrivacyInfo.xcprivacy`.
  - `lib/core/theme/app_colors.dart`, `lib/core/theme/app_typography.dart`, and `lib/core/theme/glass_card.dart` (`WhiteGlassCard`, `PureWhiteScaffold`).
  - `lib/core/database/app_database.dart` and generated `app_database.g.dart` (`Parents`, `Tablets`, `DoseSchedules`, `DoseLogs`).
  - `lib/core/error/app_logger.dart` and non-fatal `lib/main.dart` entrypoint.
- **Dependencies:** None (Foundation phase).
- **Exit Criteria:**
  - `dart run build_runner build --delete-conflicting-outputs` succeeds cleanly.
  - `flutter analyze --no-fatal-infos` passes with zero warnings or errors.
  - App boots to Pure White (`#FFFFFF`) canvas with seeded *Mom* and *Dad* profiles.

### Phase 2: Fanned Parent Deck UI & Rolling Time Wheel
- **Objective:** Build the signature caregiver home screen with fanned parent cards, three-tier stock rows, atomic check-off animations, and the iOS-style rolling time picker.
- **Deliverables:**
  - `lib/features/deck/parent_deck_screen.dart` (fanned `PageView`, header wordmark, `Go Live` pill toggle, floating glass dock).
  - `lib/features/tablets/tablet_schedule_row.dart` (animated checkbox, strikethrough completion transition, three-tier stock badge, Studio Crimson `+ Restock` swap).
  - `CupertinoDatePicker` modal bottom sheet wired to `updateScheduleTime`.
- **Dependencies:** Phase 1 completed.
- **Exit Criteria:**
  - Swiping between parent cards animates scale (`1.0 <-> 0.94`) and rotation (`0 <-> ±0.025 rad`) smoothly at 60fps.
  - Tapping a dose row updates `pendingQuantity`, animates the row to the bottom, and reverses cleanly on same-day uncheck.

### Phase 3: Tablet CRUD, Multi-Slot Scheduling, Restock & Extra Dose Flows
- **Objective:** Complete all caregiver inventory and profile management modals inside frosted-glass bottom sheets.
- **Deliverables:**
  - `lib/features/tablets/add_edit_tablet_sheet.dart` (create/edit tablet name, dosage note, initial quantity, dose per intake, low-stock threshold, and multiple daily time slots).
  - `lib/features/restock/restock_sheet.dart` (`+10`, `+20`, `+30` strip presets + custom quantity keypad).
  - `lib/core/database/dose_inventory_extension.dart` and `lib/features/restock/extra_dose_dialog.dart` (`logExtraDose` & `adjustStockDelta`).
  - `lib/features/deck/parent_profile_sheet.dart` (add, edit, delete, or reorder parent cards).
- **Dependencies:** Phase 2 completed.
- **Exit Criteria:**
  - Caregivers can add a tablet with multiple daily times (e.g., `08:30 AM` and `08:30 PM`), log an ad-hoc extra dose, and restock an empty strip back to `Normal` tier.

### Phase 4: Notification Engine, Background Isolate Actions & Live Surface
- **Objective:** Connect database mutations to OS alarm scheduling, lock-screen `Mark Given` actions, three-tier refill notifications, and the pinned `● Live` next-dose card.
- **Deliverables:**
  - `lib/core/notifications/notification_service.dart` (timezone initialization, Android 14+ exact/inexact fallback, `medotz_daily_doses`, `medotz_refill_alerts`, and `@pragma('vm:entry-point')` `notificationTapBackground`).
  - `lib/features/live_surface/live_dose_controller.dart` (reactive synchronization between active parent schedule stream and pinned notification `880001`).
- **Dependencies:** Phase 3 completed.
- **Exit Criteria:**
  - Scheduled notifications fire at the configured wall-clock time on physical Android and iOS devices.
  - Tapping `Mark Given` from the lock screen decrements stock in SQLite and triggers an immediate `0 left • Buy New` alert when the final tablet is taken.

### Phase 5: Offline JSON Backup
- **Objective:** Provide zero-cloud data portability with local JSON export and transactional restore.
- **Deliverables:**
  - `lib/core/backup/local_backup_service.dart` and glass backup/restore sheet (`medotz_backup_<timestamp>.json` export and transactional restore with alarm rescheduling).
- **Dependencies:** Phase 4 completed.
- **Exit Criteria:**
  - Exporting a JSON snapshot, wiping the database, and restoring the file recovers all parents, tablets, stock counts, and active alarms intact.

### Phase 6: Automated Verification Suite & Release Build Hardening
- **Objective:** Validate all domain invariants via automated unit/widget tests and produce verified release APK/IPA builds.
- **Deliverables:**
  - `test/dose_inventory_test.dart` (atomic check-off, same-day undo, `0` clamping, extra dose deduction).
  - `test/daily_reset_test.dart` (midnight `dateKey` rollover resetting `givenToday` while preserving `pendingQuantity`).
  - `test/stock_tier_test.dart` (`Normal -> Low Stock -> Finished -> Restocked` state transitions).
  - `test/backup_roundtrip_test.dart` (JSON export/import foreign-key integrity).
- **Dependencies:** Phases 1–5 completed.
- **Exit Criteria:**
  - `flutter analyze --no-fatal-infos` exits with status `0`.
  - `flutter test -r expanded` passes all unit and widget tests.
  - Release APK (`flutter build apk --release`) installs and launches cleanly on a physical Android device without native library or startup crashes.

---

## 8. Success Metrics & Quality Gates

| Metric Category | Target Benchmark | Verification Method |
| :--- | :--- | :--- |
| **Core Action Speed** | `< 2` taps to mark a scheduled tablet given from home screen; `1` tap from lock screen | Manual UX walkthrough & widget test |
| **Inventory Accuracy** | Zero stock drift across check-off, undo, extra dose, and background notification actions | Automated Drift transaction unit tests |
| **Cold Launch Stability** | Zero uncaught startup exceptions even if notification permissions are denied | `FlutterError` / `PlatformDispatcher` trap verification |
| **Static Analysis & Tests** | `0` analyzer issues; `100%` pass rate across `test/` suite | `flutter analyze` & `flutter test` CI gate |