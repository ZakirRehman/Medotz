import 'package:flutter/material.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:medots/features/deck/parent_deck_screen.dart';
import 'package:medots/features/onboarding/onboarding_prefs.dart';
import 'package:medots/features/onboarding/onboarding_screen.dart';

/// Minimalist Pure-White animated splash screen routing to onboarding or deck.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  bool _seenOnboarding = false;

  @override
  void initState() {
    super.initState();
    // 550ms entrance animation + 900ms hold = 1450ms total before cross-fade.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    const Interval entranceInterval = Interval(
      0.0,
      550 / 1450,
      curve: Curves.easeOutCubic,
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: entranceInterval),
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: entranceInterval),
    );

    _loadPreference();
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });
    _controller.forward();
  }

  Future<void> _loadPreference() async {
    _seenOnboarding = await hasSeenOnboarding();
  }

  Future<void> _navigateNext() async {
    final bool seen = _seenOnboarding || await hasSeenOnboarding();
    if (!mounted) return;

    final Widget destination =
        seen ? const ParentDeckScreen() : const OnboardingScreen();

    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, Animation<double> animation, _, Widget child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PureWhiteScaffold(
      body: Center(
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.hairlineBorder,
                      width: 1.0,
                    ),
                    boxShadow: WhiteGlassCard.defaultShadows,
                  ),
                  alignment: Alignment.center,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/MedotzLogo.png',
                      width: 108,
                      height: 108,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Medotz',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.6,
                    color: AppColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Caregiver Tablet & Stock Tracker',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
