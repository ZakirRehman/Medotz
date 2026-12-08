import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/error/app_logger.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/features/onboarding/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:medots/core/database/database_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.pureWhite,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    AppLogger.recordError(
      details.exception,
      details.stack,
      context: 'FlutterError',
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppLogger.recordError(error, stack, context: 'PlatformDispatcher');
    return true;
  };

  final db = AppDatabase();
  try {
    await db.seedDefaultParentsIfEmpty();
  } catch (error, stackTrace) {
    AppLogger.recordError(error, stackTrace, context: 'startup_seed');
  }

  try {
    await SharedPreferences.getInstance();
  } catch (error, stackTrace) {
    AppLogger.recordError(error, stackTrace, context: 'shared_preferences_init');
  }

  try {
    await NotificationService.instance.initialize(db: db);
    await db.syncAllActiveAlarms(NotificationService.instance);
  } catch (e, st) {
    AppLogger.recordError(e, st, context: 'NotificationService.initialize');
  }

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MedotzApp(),
    ),
  );
}

class MedotzApp extends StatelessWidget {
  const MedotzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medotz',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.pureWhite,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.electricViolet,
          brightness: Brightness.light,
          surface: AppColors.pureWhite,
        ),
        cupertinoOverrideTheme: const CupertinoThemeData(
          brightness: Brightness.light,
          primaryColor: AppColors.electricViolet,
          scaffoldBackgroundColor: AppColors.pureWhite,
          barBackgroundColor: AppColors.pureWhite,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
