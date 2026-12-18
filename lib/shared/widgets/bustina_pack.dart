import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import 'stamp_badge.dart';

/// Sealed foil pack card for mini-games and quiz in the Sfide hub.
/// Available: full-colour foil-striped wrapper, pack art, reward line, "Apri" cue.
/// Cooldown: wrapper desaturated to Carta scura with 2dp ink outline,
/// a rotated StampBadge reading the remaining time, plus plain body text.
/// Never communicate cooldown by colour alone.
class BustinaPack extends StatefulWidget {
  final String title;
  final String reward;
  final String? description;
  final Widget? artwork;
  final bool available;
  final String? cooldownText; // e.g. "18h 20m"
  final VoidCallback? onTap;
  final bool isQuiz; // quiz uses single pack with difficulty summary

  const BustinaPack({
    super.key,
    required this.title,
    required this.reward,
    this.description,
    this.artwork,
    required this.available,
    this.cooldownText,
    this.onTap,
    this.isQuiz = false,
  });

  @override
  State<BustinaPack> createState() => _BustinaPackState();
}

class _BustinaPackState extends State<BustinaPack> with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.available && widget.onTap != null;

    final Color paperColor = isDark ? colors.notteSurface : colors.card;
    final Color paperDeep = isDark ? colors.notteOutline : colors.paperDeep;
    final Color inkColor = isDark ? colors.notteText : colors.ink;
    final Color inkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;

    // Available: foil wrapper (azzurro/ocra striped). Cooldown: desaturated carta scura.
    final bool isCooldown = !widget.available;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.title,
      child: AnimatedContainer(
        duration: DesignTokens.animPress,
        curve: DesignTokens.easeEnter,
        transform: _pressed ? (Matrix4.identity()..translate(0, 1)) : Matrix4.identity(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? widget.onTap : null,
            borderRadius: BorderRadius.circular(DesignTokens.radiusL),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Container(
              padding: const EdgeInsets.all(DesignTokens.spaceL),
              decoration: BoxDecoration(
                color: isCooldown ? (isDark ? colors.notteSurface : colors.paperDeep) : paperColor,
                borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                border: Border.all(
                  color: isCooldown ? (isDark ? colors.notteOutline : colors.ink) : paperDeep,
                  width: isCooldown ? 2 : 1,
                ),
                boxShadow: enabled ? [
                  BoxShadow(
                    color: (isDark ? Colors.black : colors.paperDeep).withOpacity(0.6),
                    offset: const Offset(0, 2),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: (isDark ? Colors.black : colors.ink).withOpacity(0.14),
                    offset: const Offset(0, 8),
                    blurRadius: 18,
                  ),
                ] : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top: foil stripe indicator + title
                  Row(
                    children: [
                      if (!isCooldown) ...[
                        _FoilStripe(width: 40, isDark: isDark),
                        const SizedBox(width: DesignTokens.spaceS),
                      ] else
                        const SizedBox(width: 44),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            fontFamily: DesignTokens.fontDisplay,
                            fontSize: DesignTokens.fontSizeTitleL,
                            fontWeight: FontWeight.w400,
                            height: 1.1,
                            letterSpacing: 0.18,
                            color: isCooldown ? inkSoft : inkColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.spaceM),

                  // Artwork / illustration
                  if (widget.artwork != null)
                    Center(
                      child: SizedBox(
                        height: 80,
                        child: widget.artwork!,
                      ),
                    )
                  else
                    Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: isCooldown
                            ? (isDark ? colors.notteRaised : colors.paperDeep).withOpacity(0.5)
                            : (isDark ? colors.azzurroLight.withOpacity(0.15) : colors.azzurro.withOpacity(0.1)),
                        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                      ),
                      child: Center(
                        child: Icon(
                          widget.isQuiz ? Icons.quiz_outlined : Icons.sports_gymnastics_outlined,
                          size: 32,
                          color: isCooldown ? inkSoft : (isDark ? colors.azzurroLight : colors.azzurro),
                        ),
                      ),
                    ),

                  const SizedBox(height: DesignTokens.spaceL),

                  // Reward line
                  Row(
                    children: [
                      Icon(
                        Icons.stars_outlined,
                        size: 18,
                        color: isCooldown ? inkSoft : (isDark ? colors.ocraLight : colors.ocra),
                      ),
                      const SizedBox(width: DesignTokens.spaceS),
                      Text(
                        widget.reward,
                        style: TextStyle(
                          fontFamily: DesignTokens.fontBody,
                          fontSize: DesignTokens.fontSizeBodyM,
                          fontWeight: FontWeight.w700,
                          color: isCooldown ? inkSoft : inkColor,
                        ),
                      ),
                    ],
                  ),

                  if (widget.description != null) ...[
                    const SizedBox(height: DesignTokens.spaceS),
                    Text(
                      widget.description!,
                      style: TextStyle(
                        fontFamily: DesignTokens.fontBody,
                        fontSize: DesignTokens.fontSizeBodyM,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                        color: inkSoft,
                      ),
                    ),
                  ],

                  const SizedBox(height: DesignTokens.spaceL),

                  // Bottom: cooldown badge or "Apri" cue
                  if (isCooldown && widget.cooldownText != null) ...[
                    Row(
                      children: [
                        StampBadge(
                          label: widget.cooldownText!,
                          variant: StampVariant.neutral,
                          rotationDegrees: -3,
                        ),
                        const SizedBox(width: DesignTokens.spaceM),
                        Expanded(
                          child: Text(
                            'Disponibile tra ${widget.cooldownText}',
                            style: TextStyle(
                              fontFamily: DesignTokens.fontBody,
                              fontSize: DesignTokens.fontSizeBodyM,
                              fontWeight: FontWeight.w500,
                              color: inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else if (enabled) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'APRI',
                          style: TextStyle(
                            fontFamily: DesignTokens.fontBody,
                            fontSize: DesignTokens.fontSizeLabelL,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.84,
                            color: isDark ? colors.azzurroLight : colors.azzurro,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.spaceS),
                        Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: isDark ? colors.azzurroLight : colors.azzurro,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small foil stripe for available pack header.
class _FoilStripe extends StatelessWidget {
  final double width;
  final bool isDark;

  const _FoilStripe({required this.width, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final foilColor = isDark ? colors.ocraLight : colors.ocra;

    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            foilColor.withOpacity(0.3),
            foilColor,
            foilColor.withOpacity(0.3),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}