# Medotz — UI & Design System Specification (`DESIGN.md`)

- **Project Name:** Medotz
- **Dart Package:** `medots`
- **Bundle / Application ID:** `com.alldotstudios.medotz`
- **Studio:** AllDotStudios
- **Theme Mode:** **Strict Pure-White Light Theme ONLY (`ThemeMode.light`)**
- **Target Agent:** Antigravity (`agy`) & Flutter Engineering Workflows

---

## 1. Core Design Philosophy & Agent Mandate

Medotz uses an **80/20 Pure-White Minimalist iOS Aesthetic** engineered for calm, high-legibility daily caregiving:

1. **80% Pure White & Airy Porcelain Surfaces:** At least 80% of every screen must remain Pure White (`#FFFFFF`) or soft porcelain off-white (`#F8F9FC`) with generous breathing room, crisp `1px` hairline borders, and soft ambient elevation shadows.
2. **20% Ink & Purposeful Brand Accents:** Color is reserved strictly for typography hierarchy, interactive controls, and three-tier tablet stock alerts—never for heavy dark backgrounds or saturated full-screen fills.
3. **Strict Light-Only Enforcement:** Dark mode is **disabled** across the entire application. Do **not** use `ThemeData.dark()`, `Brightness.dark`, or dark navy/charcoal canvases anywhere in `lib/`.
4. **Native iOS Ergonomics on Android & iOS:** Combine Cupertino typography rhythm, large clean headers, inset grouped containers, rolling wheel pickers (`CupertinoDatePicker`), and tactile haptic feedback with a signature **fanned playing-card parent deck**.

---

## 2. Canonical Color Palette (`lib/core/theme/app_colors.dart`)

### 2.1 Approved Light-Theme Tokens

| Token Name | Hex / RGBA | Role & Exact Usage |
| :--- | :--- | :--- |
| `pureWhite` | `#FFFFFF` | Primary full-screen canvas, active parent deck card surface, modal sheets |
| `porcelainSurface` | `#F8F9FC` | Secondary recessed surfaces, inactive row backgrounds, input fields |
| `softSlateFill` | `#F1F5F9` | Normal stock pill background (`14 left`), unselected chip fills |
| `hairlineBorder` | `#E2E8F0` | Default `1.0px` card, row, and dock hairline borders |
| `subtleDivider` | `#EEF2F6` | Internal horizontal dividers inside sheets and grouped lists |
| `inkPrimary` | `#0F172A` | Primary headings, parent names, tablet names, active stock numbers |
| `inkSecondary` | `#475569` | Dosage notes (`1 tab after breakfast`), relation labels, subtitles |
| `inkMuted` | `#94A3B8` | Completed (`givenToday == true`) strikethrough titles, placeholders |
| `electricViolet` | `#8A38D9` | Primary brand accent: checked dose circle, active CTAs, time text, live dot |
| `violetTint` | `#F3E8FF` | Soft lavender fill for time pills (`08:30 AM`), active deck halo, icon badges |
| `violetBorder` | `#D8B4FE` | `1.0px` border around time pills and active selection rings |
| `orchidMagenta` | `#EC72F7` | Subtle gradient accent on active card rims and live-surface indicator |
| `amberText` | `#B45309` | Low-stock badge text (`3 left • Low`) |
| `amberTint` | `#FEF3C7` | Low-stock badge background fill (`1 <= pendingQuantity <= lowStockThreshold`) |
| `amberBorder` | `#FDE68A` | Low-stock row/badge hairline border |
| `studioCrimson` | `#E12222` | Critical alert: `0 left • Buy New` text, finished row border, `+ Restock` button, delete |
| `crimsonTint` | `#FEE2E2` | Finished stock pill background fill (`pendingQuantity == 0`) |
| `ambientShadow` | `Color(0x0F0F172A)` | Soft diffused drop shadow (`blurRadius: 24`, `offset: Offset(0, 8)`) |

### 2.2 Banned Colors & Patterns (Never Emit)
- **Banned:** `#0E1324` (Obsidian Navy), `#000000` full-screen canvases, `Colors.black87` card backgrounds, `ThemeData.dark()`, or `CupertinoThemeData(brightness: Brightness.dark)`.
- **Banned:** Heavy neon drop shadows or unclipped `BackdropFilter` layers inside scrolling `ListView` items.

---

## 3. Typography, Spacing & Corner Radius Scale

### 3.1 Typography Hierarchy (`lib/core/theme/app_typography.dart`)
Use system San Francisco on iOS and Inter / Roboto on Android with tight display tracking and tabular numbers (`FontFeature.tabularFigures()`) for tablet counts and clock times:

| Style Token | Size | Weight | Line Height | Letter Spacing | Color | Usage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `appTitle` | `28sp` | `w700` | `1.15` | `-0.6` | `inkPrimary` | Splash & Onboarding `Medotz` wordmark (never shown in `ParentDeckScreen` header) |
| `parentName` | `22sp` | `w700` | `1.20` | `-0.4` | `inkPrimary` | Active parent card title (`Mom`, `Dad`) |
| `sheetTitle` | `20sp` | `w700` | `1.25` | `-0.3` | `inkPrimary` | Bottom sheet & modal headers |
| `tabletTitle` | `16sp` | `w600` | `1.30` | `-0.2` | `inkPrimary` | Medicine name (`Metformin 500mg`) |
| `dosageSubtitle` | `13sp` | `w400` | `1.35` | `0.0` | `inkSecondary` | Intake instruction (`1 tab after meal`) |
| `timePill` | `12sp` | `w700` | `1.00` | `0.1` | `electricViolet` | Scheduled clock badge (`08:30 AM`) |
| `stockBadge` | `11sp` | `w600` | `1.00` | `0.1` | Tier-based | Stock status pill (`12 left`, `3 left • Low`) |
| `dockLabel` | `12sp` | `w600` | `1.00` | `0.0` | `inkPrimary` | Floating dock button labels |

### 3.2 Spacing & Radius Constants
- **Base Grid:** `4px` increments (`4, 8, 12, 16, 20, 24, 32`).
- **Screen Horizontal Margin:** `20px` header padding; `PageView` `viewportFraction: 0.90` with `8px` horizontal card gap so neighboring parent cards peek cleanly on both sides.
- **Corner Radii:**
  - Parent Deck Card (`WhiteGlassCard`): `26px`
  - Bottom Floating Glass Dock: `30px` (capsule)
  - Modal Bottom Sheets: `28px` top-left & top-right
  - Tablet Schedule Row: `18px`
  - Time Pill & `+ Restock` Button: `12px`
  - Stock Status Badge: `8px`

---

## 4. Core Theme Implementation Blueprints

Antigravity must implement these exact theme files under `lib/core/theme/`:

### 4.1 `lib/core/theme/app_colors.dart`
```dart
import 'package:flutter/material.dart';

abstract final class AppColors {
  // 80% Pure White & Porcelain Surfaces
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color porcelainSurface = Color(0xFFF8F9FC);
  static const Color softSlateFill = Color(0xFFF1F5F9);
  static const Color hairlineBorder = Color(0xFFE2E8F0);
  static const Color subtleDivider = Color(0xFFEEF2F6);

  // Primary & Secondary Ink
  static const Color inkPrimary = Color(0xFF0F172A);
  static const Color inkSecondary = Color(0xFF475569);
  static const Color inkMuted = Color(0xFF94A3B8);

  // 20% Brand & Semantic Accents
  static const Color electricViolet = Color(0xFF8A38D9);
  static const Color violetTint = Color(0xFFF3E8FF);
  static const Color violetBorder = Color(0xFFD8B4FE);
  static const Color orchidMagenta = Color(0xFFEC72F7);

  // Low Stock (Warm Amber)
  static const Color amberText = Color(0xFFB45309);
  static const Color amberTint = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  // Critical / Finished Stock (Studio Crimson)
  static const Color studioCrimson = Color(0xFFE12222);
  static const Color crimsonTint = Color(0xFFFEE2E2);

  // Soft Diffused Elevation Shadow
  static const Color ambientShadow = Color(0x0F0F172A);
}
```

---

## 5. Screen Layout Specifications

### 5.1 Header Bar (`ParentDeckScreen`)
- **Top-Left Cluster (`36px` height):** Displays **only** the `36x36` `assets/MedotzLogo.png` badge (`BorderRadius.circular(10)`, `1.0px` `hairlineBorder`, subtle shadow `Color(0x0A0F172A)`) followed by a `10px` gap and a `36px`-tall `N profiles` pill (`porcelainSurface` `#F8F9FC`, `1.0px` `hairlineBorder`, `BorderRadius.circular(12)`, `13sp` `w600` `inkSecondary` with tabular figures)—**never** a `"Medotz"` text title. Tapping the profile count pill opens `ParentProfileSheet`.
- **Top-Right Cluster:** `Manage Parents` `36x36` circular button and `○ Go Live` / `● Live On` pill aligned along the same horizontal centerline (`CrossAxisAlignment.center`).