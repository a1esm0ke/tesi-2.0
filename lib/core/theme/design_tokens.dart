import 'package:flutter/material.dart';

/// Album dei Campioni — single source of truth for colours, spacing, radii, motion, typography.
/// No raw hex in screens; all UI code consumes tokens via Theme.of(context) or these constants.
class DesignTokens {
  // ── Light — Edizione diurna ────────────────────────────────────────────
  static const Color paper = Color(0xFFF3EAD8);
  static const Color paperDeep = Color(0xFFE7D9BF);
  static const Color card = Color(0xFFFBF5E9);
  static const Color ink = Color(0xFF152238);
  static const Color inkSoft = Color(0xFF44536B);
  static const Color azzurro = Color(0xFF1D4FBF);
  static const Color azzurroDeep = Color(0xFF143A91);
  static const Color rosso = Color(0xFFC9342A);
  static const Color rossoDeep = Color(0xFFA3261F);
  static const Color ocra = Color(0xFFE2A72E);
  static const Color verde = Color(0xFF24745A);
  static const Color verdeDeep = Color(0xFF1B5A45);

  // ── Dark — Edizione notturna ──────────────────────────────────────────
  static const Color notte = Color(0xFF0E1828);
  static const Color notteSurface = Color(0xFF16243A);
  static const Color notteRaised = Color(0xFF1E304B);
  static const Color notteText = Color(0xFFF3EAD8);
  static const Color notteTextSoft = Color(0xFFC9D3E3);
  static const Color notteOutline = Color(0xFF7C90AE);
  static const Color azzurroLight = Color(0xFF8FB0FF);
  static const Color ocraLight = Color(0xFFF0BE4A);
  static const Color rossoLight = Color(0xFFFF7A6E);
  static const Color verdeLight = Color(0xFF62C99F);

  // ── Semantic aliases (kept for legacy const usages in existing screens) ──
  // Light values — dark code must use Theme.of(context).colorScheme instead.
  static const Color primary = azzurro;
  static const Color primaryLight = azzurroLight;
  static const Color primaryDark = azzurroDeep;
  static const Color accent = ocra;
  static const Color background = paper;
  static const Color surface = card;
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSoft;
  static const Color error = rossoDeep;
  static const Color success = verde;
  static const Color warning = ocra;

  // ── Spacing (4dp grid) ──
  static const double spaceXS = 4;
  static const double spaceS = 8;
  static const double spaceM = 12;
  static const double spaceL = 16;
  static const double spaceXL = 20;
  static const double spaceXXL = 32;
  static const double spaceSection = 40;

  // ── Radii ──
  static const double radiusS = 8;
  static const double radiusM = 14;
  static const double radiusL = 20;
  static const double radiusXL = 28;
  static const double radiusFull = 999;

  // ── Motion ──
  static const Duration animPress = Duration(milliseconds: 100);
  static const Duration animEnter = Duration(milliseconds: 200);
  static const Duration animReveal = Duration(milliseconds: 420);
  static const Duration animCountUp = Duration(milliseconds: 600);
  static const Curve easeEnter = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve easeOutCubic = Curves.easeOutCubic;

  // ── Typography — families ──
  static const String fontDisplay = 'Anton';
  static const String fontBody = 'Archivo';

  // Font sizes (sp) — hierarchy per DESIGN.md
  static const double fontSizeDisplayL = 44;
  static const double fontSizeDisplayM = 36;
  static const double fontSizeHeadlineL = 28;
  static const double fontSizeHeadlineM = 22;
  static const double fontSizeTitleL = 20;
  static const double fontSizeTitleM = 16;
  static const double fontSizeBodyL = 16;
  static const double fontSizeBodyM = 14;
  static const double fontSizeLabelL = 14;
  static const double fontSizeLabelS = 11;

  // Legacy size aliases (kept so existing const usages compile)
  static const double fontSizeXS = 12;
  static const double fontSizeS = 14;
  static const double fontSizeM = 16;
  static const double fontSizeL = 18;
  static const double fontSizeXL = 22;
  static const double fontSizeXXL = 28;
  static const double fontSizeXXXL = 36;

  // Legacy elevation (kept; new code uses card-stock shadows from tokens)
  static const double elevationS = 2;
  static const double elevationM = 4;
  static const double elevationL = 8;

  // Legacy anim durations
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);

  // ── FontFamily alias (legacy const usages) ──
  static const String fontFamily = fontBody; // Archivo
}