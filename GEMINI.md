# Medotz — Workspace & Engineering Rules (`GEMINI.md`)

## 1. Identity & Scope
- **App Display Name:** Medotz
- **Dart Package Name:** `medots` (always use `package:medots/...` imports; never rename the root folder or `.iml` module)
- **Application / Bundle ID:** `com.alldotstudios.medotz`
- **Studio:** AllDotStudios
- **Authoritative Docs (in order):** `Design Doc.md`, `PRD.md`, `Plan.md`

## 2. Strict Pure-White Light Theme Mandate
- **Light Mode Only:** Enforce `ThemeMode.light` across the entire app. Never use `ThemeData.dark()`, `Brightness.dark`, `CupertinoThemeData(brightness: Brightness.dark)`, `#0E1324`, or dark card surfaces.
- **80/20 Pure White Ratio:** At least 80% of every screen must remain Pure White (`#FFFFFF`) or Porcelain (`#F8F9FC`) with crisp `1.0px` hairline borders (`#E2E8F0`) and soft ambient elevation shadows (`Color(0x0F0F172A)`).
- **20% Brand & Semantic Accents:**
  - Primary Brand Accent: Electric Violet (`#8A38D9`) + soft lavender tint (`#F3E8FF`)
  - Secondary Accent: Orchid Magenta (`#EC72F7`)
  - Low Stock Warning: Warm Amber (`#B45309` text on `#FEF3C7` fill, `#FDE68A` border)
  - Finished / Critical Alert: Studio Crimson (`#E12222` border/button on `#FEE2E2` pill)
- **Glass Performance Rule:** Apply `BackdropFilter` only to container cards (`WhiteGlassCard`), modal sheets, and the 2-button floating bottom dock (`+ Add Tablet`, `Quick Edit`)—never inside individual scrolling `ListView` items.
- **Header Bar Rule:** `ParentDeckScreen`'s top-left app bar displays **only** the `36x36` `MedotzLogo.png` badge and the inline `N profiles` pill—never a `"Medotz"` text title.

## 3. Architecture & Domain Invariants
- **Offline-First Stack:** Local SQLite (`drift`), reactive state (`flutter_riverpod`), and native alarm scheduling (`flutter_local_notifications` + `timezone` + `flutter_timezone`).
- **Zero Cloud & Zero Voice:** No backend servers, no cloud accounts, no telemetry, and **no voice entry / speech-to-text / microphone features or permissions**.
- **Atomic Inventory:** Every dose check-off, same-day undo, restock, and extra dose must execute inside a Drift `db.transaction(...)`, clamping `pendingQuantity` at `0`. Never decrement stock merely when a notification fires; decrement only on user confirmation.
- **Deterministic Daily Reset:** Resolve `givenToday` dynamically via `DoseLogs` matched against local `dateKey` (`YYYY-MM-DD`) with `UNIQUE(scheduleId, dateKey)` so schedules reset automatically at midnight.
- **Non-Colliding Notification IDs:**
  - `1..499999`: Daily dose schedules (`DoseSchedules.id`)
  - `500001..879999`: Refill alerts (`500000 + Tablets.id`)
  - `880001`: Pinned `● Live` next-dose notification

## 4. Cross-Platform Release Hardening
- **Android:** `compileSdk = 37`, `targetSdk = 36`, `minSdk = 24`, `isCoreLibraryDesugaringEnabled = true` (`com.android.tools:desugar_jdk_libs:2.1.4`), `useLegacyPackaging = true`, `extractNativeLibs="true"`, `isMinifyEnabled = false` and `isShrinkResources = false` in release, `super.onCreate(savedInstanceState)` called first in `MainActivity.kt` with edge-to-edge wrapped in `try / catch`, and graceful fallback from `exactAllowWhileIdle` to `inexactAllowWhileIdle`.
- **iOS:** `PrivacyInfo.xcprivacy` declaring `UserDefaults` (`CA92.1`) and `FileTimestamp` (`C617.1`), `CFBundleDisplayName` set to `Medotz`, and decoupled `try / catch` bridges for any Live Activity calls.
- **Startup:** Wrap pre-`runApp` DB seeding and notification initialization in `try / catch` blocks with `FlutterError.onError` and `PlatformDispatcher.instance.onError` traps installed.

## 5. Mandatory Verification Gate
Implement strictly one phase at a time and pause for user review between phases. After every phase or Dart/Drift modification, run:
1. `dart run build_runner build --delete-conflicting-outputs` (when Drift schemas change)
2. `flutter analyze --no-fatal-infos` (must report zero errors/warnings)
3. `flutter test -r expanded` (all tests must pass)
