import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:medots/core/theme/app_colors.dart';

/// Translucent Pure-White glass card container with a single hoisted blur layer.
class WhiteGlassCard extends StatelessWidget {
  const WhiteGlassCard({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.borderColor,
    this.borderWidth = 1.0,
    this.surfaceAlpha = 0.90,
    this.boxShadow,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double borderWidth;
  final double surfaceAlpha;
  final List<BoxShadow>? boxShadow;

  static const BorderRadius defaultRadius = BorderRadius.all(
    Radius.circular(26),
  );

  static const List<BoxShadow> defaultShadows = [
    BoxShadow(
      color: Color(0x120F172A),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x070F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final BorderRadius resolvedRadius = borderRadius ?? defaultRadius;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: boxShadow ?? defaultShadows,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: resolvedRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.pureWhite.withValues(alpha: surfaceAlpha),
                  AppColors.porcelainSurface.withValues(alpha: surfaceAlpha),
                ],
              ),
              border: Border.all(
                color: borderColor ?? AppColors.hairlineBorder,
                width: borderWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Pure-White light-only scaffold with a subtle top-right lavender ambient wash.
class PureWhiteScaffold extends StatelessWidget {
  const PureWhiteScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      extendBody: false,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.95, -0.95),
                    radius: 1.15,
                    colors: [
                      AppColors.violetTint.withValues(alpha: 0.75),
                      AppColors.pureWhite.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.75],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(bottom: false, child: body),
        ],
      ),
    );
  }
}

/// Frosted Pure-White modal bottom sheet container with drag handle.
class PureWhiteSheetContainer extends StatelessWidget {
  const PureWhiteSheetContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    const BorderRadius sheetRadius = BorderRadius.vertical(
      top: Radius.circular(28),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRRect(
        borderRadius: sheetRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.pureWhite.withValues(alpha: 0.94),
              borderRadius: sheetRadius,
              border: const Border(
                top: BorderSide(color: AppColors.hairlineBorder, width: 1.0),
                left: BorderSide(color: AppColors.hairlineBorder, width: 1.0),
                right: BorderSide(color: AppColors.hairlineBorder, width: 1.0),
              ),
              boxShadow: WhiteGlassCard.defaultShadows,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: padding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.hairlineBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Flexible(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
