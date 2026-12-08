# Medotz — Product & Technical Architecture Specification

Document Version: 1.0  
Project Name: Medotz  
Dart Package Name: medots  
Application / Bundle ID: com.alldotstudios.medotz  
Studio: AllDotStudios  
Primary Platforms: Android (minSdk 24, compileSdk 37, targetSdk 36, core library desugaring enabled) and iOS (iOS 15.0+, Xcode 26 / iOS 26 SDK)  
Architecture Model: Offline-first local SQLite persistence (Drift), reactive state management (Riverpod), and native OS alarm scheduling (flutter_local_notifications)

---

## 1. Purpose & Product Scope

Medotz is an offline-first caregiver medication reminder and tablet inventory tracker designed for managing parents' daily medicines. It combines the local-first domain reliability of Futsch1/medTimer (idempotent intake logs, stock countdowns, threshold-based refill alerts, ad-hoc extra doses, and portable local backups) with the minimalist AllDotStudios Glass UI.

### Core Functional Requirements

1. **Multi-Parent Profile Deck:** Store separate medication profiles for multiple parents or family members (for example, Mom and Dad) presented as a fanned playing-card deck.
2. **Tablet & Inventory Storage:** Record each tablet's name, dosage instruction note, current pending tablet count, tablets consumed per intake, and low-stock alert threshold.
3. **Flexible Daily Schedules:** Attach one or more daily reminder times to each tablet and adjust times via an iOS-style rolling time wheel (`CupertinoDatePicker`).
4. **Atomic Dose Check-Off & Same-Day Undo:** Marking a scheduled dose as given logs today's intake, subtracts `dosePerIntake` from `pendingQuantity`, and moves the row to the bottom of the active parent card. Unchecking within the same calendar day reverses the log and restores the subtracted tablets.
5. **Automatic Daily Reset:** At midnight local time, daily check-off states reset automatically for the new calendar day without altering remaining tablet quantities or historical logs.
6. **Three-Tier Stock & Refill Alerts:** Track normal, low-stock, and finished inventory states visually on each row and trigger local OS refill notifications before and immediately when a strip reaches zero.
7. **One-Tap Strip Restocking & Extra Doses:** Provide quick strip restock presets (+10, +20, +30, or custom count) when tablets run out, plus an ad-hoc extra dose action for unscheduled intake.
8. **Lock-Screen Actions & Pinned Live Card:** Support an inline `Mark Given` button directly inside scheduled dose notifications and an optional pinned `● Live` lock-screen notification showing the next pending dose.
9. **Offline Backup:** Export and restore full caregiver schedules via local JSON files without requiring cloud accounts.

---

## 2. Visual Identity & Design System (AllDotStudios Pure-White Light UI)

### 2.1 Color Tokens (`lib/core/theme/app_colors.dart`)

- **Pure White (`#FFFFFF`) & Porcelain (`#F8F9FC`):** Primary 80% full-screen light canvas (`ThemeMode.light` only), active parent deck surfaces, recessed rows, and modal sheets.
- **Soft Slate Fill (`#F1F5F9`) & Hairline Border (`#E2E8F0`):** Normal stock pill background (`14 left`) and crisp `1.0px` card/row/dock borders.
- **Primary & Secondary Ink (`#0F172A`, `#475569`, `#94A3B8`):** High-contrast tablet names and parent titles (`#0F172A`), dosage notes (`#475569`), and completed strikethrough text (`#94A3B8`).
- **Electric Violet (`#8A38D9`) & Violet Tint (`#F3E8FF`):** Primary brand accent, checked dose circle, time pill badge text/fill, and live-mode dot.
- **Orchid Magenta (`#EC72F7`):** Subtle gradient accent on active card rims and live-surface indicator.
- **Warm Amber (`#B45309` text on `#FEF3C7` fill):** Low-stock warning badge (`3 left • Low`).
- **Studio Crimson (`#E12222` border/button on `#FEE2E2` fill):** Critical alert state for finished (`0 left • Buy New`) tablet rows, `+ Restock` buttons, and destructive actions.
- **Ambient Shadow (`Color(0x0F0F172A)`):** Soft diffused drop shadow (`blurRadius: 24`, `offset: Offset(0, 8)`).

### 2.2 Frosted-Glass Surface Construction (`lib/core/theme/glass_card.dart`)

- **`WhiteGlassCard` Widget:** Wraps a `ClipRRect(borderRadius: BorderRadius.circular(26))` around a single `BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16))`, paired with a translucent Pure White fill, `1.0px` `#E2E8F0` hairline border, and soft ambient shadow (`Color(0x0F0F172A)`).
- **Performance Rule:** Apply `BackdropFilter` only to top-level container cards (`WhiteGlassCard`), modal bottom sheets, and the floating bottom dock. Avoid placing individual `BackdropFilter` layers inside scrolling `ListView` rows so frame rates stay smooth on mid-range devices.

### 2.3 Screen & Component Layout Rules

1. **Header Bar:** Displays the `Medotz` wordmark on the left and the `○ Go Live` / `● Live On` pill toggle on the right.
2. **Fanned Parent Deck (`PageView.builder`):**
   - Uses `viewportFraction: 0.90` so adjacent parent cards peek from the left and right edges.
   - Applies `AnimatedScale` (`1.0` active, `0.94` inactive) and subtle rotation (`0.0` active, `-0.025 rad` left, `+0.025 rad` right) to create a physical playing-card deck feel.
3. **Tablet Schedule Row (`TabletScheduleRow`):**
   - **Leading Control:** `28x28` circular checkbox (`Electric Violet` fill when checked). When `pendingQuantity == 0` and `givenToday == false`, swaps to a `Studio Crimson` `#E12222` **`+ Restock`** button.
   - **Center Content:** Tablet name (strikethrough and `#94A3B8` muted ink / `56%` row opacity when `givenToday == true`), dosage note subtitle, and the three-tier stock badge (`12 left`, `3 left • Low`, or `0 left • Buy New`).
   - **Trailing Control:** Tappable clock pill (`08:30 AM` on `#F3E8FF`) opening a `290px` Pure White modal with a `CupertinoDatePicker` rolling time wheel.
4. **Bottom Floating Glass Dock:** Capsule `WhiteGlassCard` (`borderRadius: 30`) suspended above the bottom safe area with strictly two actions: `+ Add Tablet` and `Quick Edit` (no voice/microphone entry).

---

## 3. Repository File Structure

```text
medots/
├── Design Doc.md
├── PRD.md
├── Plan.md
├── GEMINI.md
├── .agent/
│   └── rules/
│       └── medotz-rules.md
├── pubspec.yaml
├── android/
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml
│           └── kotlin/com/alldotstudios/medotz/
│               └── MainActivity.kt
├── ios/
│   └── Runner/
│       ├── Info.plist
│       └── PrivacyInfo.xcprivacy
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── backup/
│   │   │   └── local_backup_service.dart
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── app_database.g.dart
│   │   │   └── dose_inventory_extension.dart
│   │   ├── error/
│   │   │   └── app_logger.dart
│   │   ├── notifications/
│   │   │   └── notification_service.dart
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       └── glass_card.dart
│   └── features/
│       ├── deck/
│       │   ├── parent_deck_screen.dart
│       │   └── parent_profile_sheet.dart
│       ├── tablets/
│       │   ├── tablet_schedule_row.dart
│       │   └── add_edit_tablet_sheet.dart
│       ├── restock/
│       │   ├── restock_sheet.dart
│       │   └── extra_dose_dialog.dart
│       └── live_surface/
│           └── live_dose_controller.dart
└── test/
    ├── dose_inventory_test.dart
    ├── daily_reset_test.dart
    ├── stock_tier_test.dart
    └── backup_roundtrip_test.dart