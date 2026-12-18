import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import 'figurina_card.dart';

/// Avatar display using the new FigurinaCard visual language.
/// Keeps the same constructor/API so existing screens compile.
/// Shows the tier figurine (idle pose) with die-cut keyline, optional photo medallion,
/// tier badge, and score/progress using CompactProgressStrip.
class AvatarDisplay extends StatelessWidget {
  final UserProfile? profile;
  final double size;
  final bool showTierBadge;
  final VoidCallback? onTap;

  const AvatarDisplay({
    super.key,
    this.profile,
    this.size = 120,
    this.showTierBadge = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final BodyTier tier = profile?.bodyTier ?? BodyTier.lean;
    final int currentScore = profile?.totalScore ?? 0;
    final int nextThreshold = profile?.nextTierThreshold ?? 100;
    final double progress = profile?.tierProgress ?? 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Figurina card compact variant (replaces solid circle)
          FigurinaCard.compact(
            name: profile?.playerName ?? 'Campione',
            score: currentScore,
            tier: tier,
            photoUrl: profile?.profileImageUrl,
            onTap: onTap,
          )
              .animate()
              .scale(
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
              ),

          if (showTierBadge) ...[
            const SizedBox(height: DesignTokens.spaceM),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tier == BodyTier.heavy
                          ? 'Livello massimo'
                          : 'Prossimo livello: $nextThreshold pts',
                      style: TextStyle(
                        fontFamily: DesignTokens.fontBody,
                        fontSize: DesignTokens.fontSizeBodyM,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context)
                            .extension<AlbumColors>()?.inkSoft ?? DesignTokens.inkSoft,
                      ),
                    ),
                    Text(
                      '$currentScore / ${tier == BodyTier.heavy ? currentScore : nextThreshold}',
                      style: TextStyle(
                        fontFamily: DesignTokens.fontBody,
                        fontSize: DesignTokens.fontSizeBodyM,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: Theme.of(context)
                            .extension<AlbumColors>()?.azzurro ?? DesignTokens.azzurro,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceXS),
                // Use CompactProgressStrip style bar instead of LinearProgressIndicator
                ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                  child: SizedBox(
                    height: 8,
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: (Theme.of(context)
                                    .extension<AlbumColors>()?.inkSoft ?? DesignTokens.inkSoft)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: progress.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _tierColor(tier, context),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(
              delay: const Duration(milliseconds: 300),
              duration: DesignTokens.animNormal,
            ),
          ],
        ],
      ),
    );
  }

  Color _tierColor(BodyTier tier, BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    switch (tier) {
      case BodyTier.lean:
        return colors.azzurro;
      case BodyTier.normal:
        return colors.ocra;
      case BodyTier.heavy:
        return colors.ocra;
    }
  }
}

/// TierProgressRing — kept for backwards compatibility if used elsewhere,
/// but now uses the new design tokens (no ring/gauge per DESIGN.md).
/// TODO: replace usages with ProgressStrip/CompactProgressStrip.
class TierProgressRing extends StatelessWidget {
  final BodyTier tier;
  final double progress;
  final double size;
  final double strokeWidth;

  const TierProgressRing({
    required this.tier,
    required this.progress,
    super.key,
    this.size = 100,
    this.strokeWidth = 8,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;

    Color trackColor;
    Color progressColor;

    switch (tier) {
      case BodyTier.lean:
        trackColor = colors.azzurro.withOpacity(0.15);
        progressColor = colors.azzurro;
      case BodyTier.normal:
        trackColor = colors.ocra.withOpacity(0.15);
        progressColor = colors.ocra;
      case BodyTier.heavy:
        trackColor = colors.ocra.withOpacity(0.15);
        progressColor = colors.ocra;
    }

    // DESIGN.md says: no ring/gauge progress. This is a compatibility shim.
    // Render as a horizontal strip instead.
    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size * 0.8,
            height: 8,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.spaceS),
          Text(
            '${(progress * 100).round()}%',
            style: TextStyle(
              fontFamily: DesignTokens.fontBody,
              fontSize: DesignTokens.fontSizeBodyL,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}