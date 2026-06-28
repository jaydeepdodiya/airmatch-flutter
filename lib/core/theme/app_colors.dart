import 'package:flutter/material.dart';

/// AirMatch premium color palette — aviation-inspired indigo + sunset coral.
abstract final class AppColors {
  // ── Brand ─────────────────────────────────────────────────────────────
  /// Electric indigo — sky at 35,000 ft
  static const primary = Color(0xFF3D5AFE);
  static const primaryDark = Color(0xFF8C9EFF);

  /// Sunset coral — the moment wheels touch down
  static const accent = Color(0xFFFF6E40);
  static const accentDark = Color(0xFFFF9E80);

  // ── Surface gradient stops ────────────────────────────────────────────
  static const gradientStart = Color(0xFF3D5AFE);
  static const gradientEnd = Color(0xFF5C6BC0);
  static const gradientStartDark = Color(0xFF1A237E);
  static const gradientEndDark = Color(0xFF283593);

  // ── Match score chips ─────────────────────────────────────────────────
  static const matchHigh = Color(0xFF00897B);
  static const matchHighDark = Color(0xFF64FFDA);
  static const matchLow = Color(0xFFFF6D00);
  static const matchLowDark = Color(0xFFFFAB40);

  // ── Status ────────────────────────────────────────────────────────────
  static const success = Color(0xFF00897B);
  static const warning = Color(0xFFF57C00);
  static const error = Color(0xFFD32F2F);
  static const errorDark = Color(0xFFEF9A9A);

  // ── Neutral surface layers ────────────────────────────────────────────
  static const surfaceSubtle = Color(0xFFF5F5F7);
  static const divider = Color(0xFFE0E0E0);
  static const shimmerBase = Color(0xFFEEEEEE);
  static const shimmerHighlight = Color(0xFFFAFAFA);
  static const shimmerBaseDark = Color(0xFF2C2C2E);
  static const shimmerHighlightDark = Color(0xFF3A3A3C);
}
