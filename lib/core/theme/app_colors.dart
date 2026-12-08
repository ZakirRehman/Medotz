import 'package:flutter/material.dart';

/// Canonical Pure-White 80/20 light-theme color palette for Medotz.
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

  // Low Stock Warning (Warm Amber)
  static const Color amberText = Color(0xFFB45309);
  static const Color amberTint = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  // Critical / Finished Stock (Studio Crimson)
  static const Color studioCrimson = Color(0xFFE12222);
  static const Color crimsonTint = Color(0xFFFEE2E2);

  // Soft Diffused Elevation Shadow
  static const Color ambientShadow = Color(0x0F0F172A);
}
