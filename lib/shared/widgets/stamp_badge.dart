import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Rectangular ink stamp badge with optional rotation.
/// Variants: neutral (ink), azzurro, verde, rosso, ocra — always verified contrast pairs.
class StampBadge extends StatelessWidget {
  final String label;
  final StampVariant variant;
  final double rotationDegrees;
  final EdgeInsetsGeometry padding;
  final double borderWidth;

  const StampBadge({
    super.key,
    required this.label,
    this.variant = StampVariant.neutral,
    this.rotationDegrees = -3,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    late Color bg;
    late Color fg;
    late Color border;

    switch (variant) {
      case StampVariant.neutral:
        bg = isDark ? colors!.notteRaised : colors!.card;
        fg = isDark ? colors.notteText : colors.ink;
        border = isDark ? colors.notteOutline : colors.ink;
      case StampVariant.azzurro:
        bg = isDark ? colors!.azzurroLight.withOpacity(0.18) : colors!.azzurro.withOpacity(0.12);
        fg = isDark ? colors.azzurroLight : colors.azzurro;
        border = isDark ? colors.azzurroLight : colors.azzurro;
      case StampVariant.verde:
        bg = isDark ? colors!.verdeLight.withOpacity(0.18) : colors!.verde.withOpacity(0.12);
        fg = isDark ? colors.verdeLight : colors.verde;
        border = isDark ? colors.verdeLight : colors.verde;
      case StampVariant.rosso:
        bg = isDark ? colors!.rossoLight.withOpacity(0.18) : colors!.rossoDeep.withOpacity(0.12);
        fg = isDark ? colors.rossoLight : colors.rossoDeep;
        border = isDark ? colors.rossoLight : colors.rossoDeep;
      case StampVariant.ocra:
        bg = isDark ? colors!.ocraLight.withOpacity(0.18) : colors!.ocra.withOpacity(0.12);
        fg = isDark ? colors.ocraLight : colors.ink;
        border = isDark ? colors.ocraLight : colors.ink;
    }

    return Transform.rotate(
      angle: rotationDegrees * 3.1415926535 / 180,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: borderWidth),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeLabelS,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.88,
            color: fg,
          ),
        ),
      ),
    );
  }
}

enum StampVariant {
  neutral,
  azzurro,
  verde,
  rosso,
  ocra,
}

/// Predefined cooldown stamp with remaining time text.
class CooldownStamp extends StatelessWidget {
  final String remainingText;

  const CooldownStamp({super.key, required this.remainingText});

  @override
  Widget build(BuildContext context) => StampBadge(
        label: 'Disponibile tra $remainingText',
        variant: StampVariant.neutral,
        rotationDegrees: -2,
      );
}

/// "NUOVO" stamp for new figurine/items.
class NewStamp extends StatelessWidget {
  const NewStamp({super.key});

  @override
  Widget build(BuildContext context) => const StampBadge(
        label: 'NUOVO',
        variant: StampVariant.azzurro,
        rotationDegrees: -3,
      );
}

/// "COMPLETATO" stamp.
class CompletedStamp extends StatelessWidget {
  const CompletedStamp({super.key});

  @override
  Widget build(BuildContext context) => const StampBadge(
        label: 'COMPLETATO',
        variant: StampVariant.verde,
        rotationDegrees: -3,
      );
}

/// "APPROVATO" stamp for quest videos.
class ApprovedStamp extends StatelessWidget {
  const ApprovedStamp({super.key});

  @override
  Widget build(BuildContext context) => const StampBadge(
        label: 'APPROVATO',
        variant: StampVariant.verde,
        rotationDegrees: -2,
      );
}