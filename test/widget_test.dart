import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:medots/features/deck/week_calendar_strip.dart';
import 'package:medots/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppDatabase> _pumpSeededApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'has_seen_onboarding': true,
  });
  final db = AppDatabase(NativeDatabase.memory());
  await db.seedDefaultParentsIfEmpty();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MedotzApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

Future<void> _disposeAppAndDb(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.runAsync(db.close);
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
    'Renders logo badge, 2 profiles pill, Mom, Metformin 500mg, 12 left, and 08:30 AM in light mode',
    (WidgetTester tester) async {
      final db = await _pumpSeededApp(tester);

      expect(find.text('Medotz'), findsNothing);
      expect(find.text('2 profiles'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == 'assets/MedotzLogo.png',
        ),
        findsOneWidget,
      );
      expect(find.text('Mom'), findsOneWidget);
      expect(find.text('Metformin 500mg'), findsOneWidget);
      expect(find.text('12 left'), findsOneWidget);
      expect(find.text('08:30 AM'), findsOneWidget);
      expect(find.text('Add Tablet'), findsOneWidget);
      expect(find.text('Quick Edit'), findsOneWidget);
      expect(find.text('Voice'), findsNothing);

      final ThemeData theme = Theme.of(
        tester.element(find.text('2 profiles')),
      );
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.pureWhite);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Tapping dose checkbox decrements stock to 11 left and same-day undo restores 12 left',
    (WidgetTester tester) async {
      final db = await _pumpSeededApp(tester);

      expect(find.text('12 left'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mark dose given'));
      await tester.pumpAndSettle();

      expect(find.text('11 left'), findsOneWidget);
      expect(find.text('Mother • 1 of 1 given today'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Undo dose given'));
      await tester.pumpAndSettle();

      expect(find.text('12 left'), findsOneWidget);
      expect(find.text('Mother • 0 of 1 given today'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Swiping left on PageView transitions active parent card from Mom to Dad',
    (WidgetTester tester) async {
      final db = await _pumpSeededApp(tester);

      final AnimatedScale initialMomScale = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.text('Mom'),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(initialMomScale.scale, 1.0);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 800);
      await tester.pumpAndSettle();

      final AnimatedScale momScaleAfter = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.text('Mom'),
          matching: find.byType(AnimatedScale),
        ),
      );
      final AnimatedScale dadScaleAfter = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.text('Dad'),
          matching: find.byType(AnimatedScale),
        ),
      );

      expect(momScaleAfter.scale, 0.94);
      expect(dadScaleAfter.scale, 1.0);
      expect(find.text('Father • 0 of 0 given today'), findsOneWidget);
      expect(find.text('No tablets scheduled for Dad'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Add Tablet modal creates a new tablet and renders it on active parent card',
    (WidgetTester tester) async {
      final db = await _pumpSeededApp(tester);

      await tester.tap(find.text('Add Tablet'));
      await tester.pumpAndSettle();

      expect(find.text('Save Tablet'), findsOneWidget);

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Atorvastatin 20mg');
      await tester.enterText(textFields.at(1), '1 tab at bedtime');
      await tester.ensureVisible(find.text('Save Tablet'));
      await tester.tap(find.text('Save Tablet'));
      await tester.pumpAndSettle();

      expect(find.text('Atorvastatin 20mg'), findsOneWidget);
      expect(find.text('10 left'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Quick Edit toggles inline stock steppers and extra dose sheet',
    (WidgetTester tester) async {
      final db = await _pumpSeededApp(tester);

      await tester.tap(find.text('Quick Edit'));
      await tester.pumpAndSettle();

      expect(find.text('-1'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('+ Extra'), findsOneWidget);

      await tester.tap(find.text('+1'));
      await tester.pumpAndSettle();
      expect(find.text('13 left'), findsOneWidget);

      await tester.tap(find.text('-1'));
      await tester.pumpAndSettle();
      expect(find.text('12 left'), findsOneWidget);

      await tester.tap(find.text('+ Extra'));
      await tester.pumpAndSettle();
      expect(find.text('Deduct Extra Dose'), findsOneWidget);

      await tester.tap(find.text('Deduct Extra Dose'));
      await tester.pumpAndSettle();

      expect(find.text('11 left'), findsOneWidget);
      expect(find.text('Mother • 0 of 1 given today'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Restock sheet replenishes a finished tablet back to normal tier',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'has_seen_onboarding': true,
      });
      final db = AppDatabase(NativeDatabase.memory());
      final int momId = await db.upsertParent(
        name: 'Mom',
        relationLabel: 'Mother',
      );
      await db.createTabletWithSchedules(
        parentId: momId,
        tabletName: 'Calcium 500mg',
        dosageNote: '1 tab daily',
        pendingQuantity: 0,
        dosePerIntake: 1,
        lowStockThreshold: 5,
        timeSlots: const [(hour: 9, minute: 0)],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MedotzApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0 left • Buy New'), findsOneWidget);
      expect(find.text('+ Restock'), findsOneWidget);

      await tester.tap(find.text('+ Restock'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm Restock'), findsOneWidget);
      await tester.tap(find.text('+20 tabs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Restock'));
      await tester.pumpAndSettle();

      expect(find.text('20 left'), findsOneWidget);
      expect(find.text('+ Restock'), findsNothing);
      expect(find.bySemanticsLabel('Mark dose given'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'WeekCalendarStrip renders cleanly on 390x844 with zero card/dock overlap and date switching',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = await _pumpSeededApp(tester);

      expect(find.byType(WeekCalendarStrip), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      expect(find.bySemanticsLabel('Open month calendar picker'), findsOneWidget);

      final Rect pageViewRect = tester.getRect(find.byType(PageView));
      final Rect dockRect = tester.getRect(
        find.ancestor(
          of: find.text('Add Tablet'),
          matching: find.byType(WhiteGlassCard),
        ),
      );
      expect(pageViewRect.bottom <= dockRect.top, isTrue);

      final String targetWeekday =
          DateTime.now().weekday == DateTime.sunday ? 'Mon' : 'Sun';
      await tester.tap(find.text(targetWeekday));
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsOneWidget);
      expect(find.textContaining('Viewing '), findsWidgets);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsNothing);
      expect(find.textContaining('Viewing '), findsNothing);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'Decrementing tablet to 0 shows finished alert banner, snackbar, and + Restock',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'has_seen_onboarding': true,
      });
      final db = AppDatabase(NativeDatabase.memory());
      final int momId = await db.upsertParent(
        name: 'Mom',
        relationLabel: 'Mother',
      );
      await db.createTabletWithSchedules(
        parentId: momId,
        tabletName: 'Aspirin 75mg',
        dosageNote: '1 tab after breakfast',
        pendingQuantity: 1,
        dosePerIntake: 1,
        lowStockThreshold: 5,
        timeSlots: const [(hour: 8, minute: 30)],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MedotzApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quick Edit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('-1'));
      await tester.pumpAndSettle();

      expect(
        find.text('Aspirin 75mg finished — Buy a new strip & tap + Restock'),
        findsOneWidget,
      );
      expect(
        find.text('Aspirin 75mg is finished! Time to buy a new strip.'),
        findsOneWidget,
      );
      expect(find.text('0 left • Buy New'), findsOneWidget);
      expect(find.text('+ Restock'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'First launch transitions SplashScreen -> 3-card OnboardingScreen -> ParentDeckScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'has_seen_onboarding': false,
      });
      final db = AppDatabase(NativeDatabase.memory());
      await db.seedDefaultParentsIfEmpty();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MedotzApp(),
        ),
      );

      // Splash screen renders immediately during initial entrance animation.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Caregiver Tablet & Stock Tracker'), findsOneWidget);

      // Advance past splash hold and cross-fade into OnboardingScreen.
      await tester.pumpAndSettle();
      expect(find.text('All Parents in One Card Deck'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('One-Tap Doses & Rolling Wheel'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Never Run Out of Strips'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Mom'), findsOneWidget);
      expect(find.text('Metformin 500mg'), findsOneWidget);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('has_seen_onboarding'), isTrue);

      await _disposeAppAndDb(tester, db);
    },
  );

  testWidgets(
    'AddEditTabletSheet exposes Scan QR / Barcode & Auto-Fill Info and MedicineInfoSheet opens on row tap',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'has_seen_onboarding': true,
      });
      final db = AppDatabase(NativeDatabase.memory());
      final int momId = await db.upsertParent(
        name: 'Mom',
        relationLabel: 'Mother',
      );
      await db.createTabletWithSchedules(
        parentId: momId,
        tabletName: 'Metformin 500mg',
        dosageNote: '1 tab after breakfast',
        pendingQuantity: 12,
        dosePerIntake: 1,
        lowStockThreshold: 5,
        timeSlots: const [(hour: 8, minute: 30)],
        purposeSummary: 'Helps control blood sugar levels.',
        usageInstructions: 'Take orally with morning meal.',
        infoSource: 'OpenFDA Drug Label',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MedotzApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tapping tablet title opens MedicineInfoSheet with cached info.
      await tester.tap(find.text('Metformin 500mg'));
      await tester.pumpAndSettle();

      expect(find.text("Why It's Used"), findsOneWidget);
      expect(
        find.text('Helps control blood sugar levels.'),
        findsOneWidget,
      );
      expect(find.text('When & How to Take'), findsOneWidget);
      expect(
        find.text('Take orally with morning meal.'),
        findsOneWidget,
      );
      expect(find.text('OpenFDA Drug Label'), findsOneWidget);
      expect(
        find.text("General reference only — follow your doctor's prescription"),
        findsOneWidget,
      );

      // Dismiss MedicineInfoSheet.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Open Add Tablet sheet and verify scanner + auto-fill + offline fields.
      await tester.tap(find.text('Add Tablet'));
      await tester.pumpAndSettle();

      expect(find.text('Scan QR / Barcode'), findsOneWidget);
      expect(find.text('Auto-Fill Info'), findsOneWidget);
      expect(find.text("Why It's Used"), findsOneWidget);
      expect(find.text('When & How to Take'), findsOneWidget);

      await _disposeAppAndDb(tester, db);
    },
  );
}
