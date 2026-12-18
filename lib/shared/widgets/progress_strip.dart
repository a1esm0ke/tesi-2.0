import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../../core/services/score_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Horizontal segmented strip from 0 to next tier threshold.
/// Tick labels at 100 and 500, current score pin with tabular figures.
/// Semantics: progress bar value + text "320 di 500 punti per Grosso".
class ProgressStrip extends ConsumerWidget {
  final int score;
  final double height;
  final bool showLabels;

  const ProgressStrip({
    super.key,
    required this.score,
    this.height = 14,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final ocra = colors?.ocra ?? DesignTokens.ocra;

    // Tier thresholds (from domain rules)
    const int leanMax = 100;
    const int normalMax = 500;

    int currentThreshold;
    String nextTierLabel;
    Color progressColor;

    if (score <= leanMax) {
      currentThreshold = leanMax;
      nextTierLabel = 'Normale';
      progressColor = azzurro;
    } else if (score <= normalMax) {
      currentThreshold = normalMax;
      nextTierLabel = 'Grosso';
      progressColor = ocra;
    } else {
      // Beyond Grosso — show progress to a virtual next mark (e.g., 1000)
      currentThreshold = (score / 500).ceil() * 500;
      nextTierLabel = 'Grosso+';
      progressColor = ocra;
    }

    final double progress = (score / currentThreshold).clamp(0.0, 1.0);
    final int displayTarget = currentThreshold;

    // Determine tick positions (0, 100, 500 or 0, 100, 500, currentThreshold)
    final List<int> tickValues = <int>[0, leanMax];
    if (currentThreshold > leanMax) tickValues.add(normalMax);
    if (currentThreshold > normalMax) tickValues.add(currentThreshold);

    return Semantics(
      label: '$score di $displayTarget punti per $nextTierLabel',
      value: progress.toStringAsFixed(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Track + fill
          SizedBox(
            height: height,
            child: Stack(
              children: [
                // Background track
                Container(
                  decoration: BoxDecoration(
                    color: inkSoft.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(height / 2),
                    border: Border.all(color: inkSoft.withOpacity(0.3), width: 1),
                  ),
                ),
                // Progress fill
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
                // Current score pin (triangle marker)
                Positioned(
                  left: progress * MediaQuery.of(context).size.width * 0.9,
                  top: -2,
                  child: _ScorePin(
                    color: progressColor,
                    score: score,
                    textColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (showLabels) ...[
            const SizedBox(height: DesignTokens.spaceS),
            // Tick labels - distributed evenly
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: tickValues.map((v) {
                return Expanded(
                  child: Text(
                    v.toString(),
                    style: TextStyle(
                      fontFamily: DesignTokens.fontBody,
                      fontSize: DesignTokens.fontSizeLabelS,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: inkSoft,
                    ),
                    textAlign: v == 0
                        ? TextAlign.left
                        : (v == tickValues.last ? TextAlign.right : TextAlign.center),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small triangular pin with score number.
class _ScorePin extends StatelessWidget {
  final Color color;
  final int score;
  final Color textColor;

  const _ScorePin({
    required this.color,
    required this.score,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          transform: Matrix4.rotationZ(0.785398), // 45 deg
          decoration: BoxDecoration(color: color),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          ),
          child: Text(
            score.toString(),
            style: TextStyle(
              fontFamily: DesignTokens.fontBody,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact version for FigurinaCard compact variant.
class CompactProgressStrip extends StatelessWidget {
  final int score;
  final int maxScore;

  const CompactProgressStrip({
    super.key,
    required this.score,
    required this.maxScore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final ocra = colors?.ocra ?? DesignTokens.ocra;

    Color progressColor;
    if (maxScore <= 100) progressColor = azzurro;
    else if (maxScore <= 500) progressColor = ocra;
    else progressColor = ocra;

    final double progress = (score / maxScore).clamp(0.0, 1.0);

    return Semantics(
      label: '$score di $maxScore punti',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double trackWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : 80;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 8,
                width: trackWidth,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: inkSoft.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: trackWidth * progress,
                      decoration: BoxDecoration(
                        color: progressColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$score / $maxScore',
                style: TextStyle(
                  fontFamily: DesignTokens.fontBody,
                  fontSize: DesignTokens.fontSizeLabelS,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: inkSoft,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}