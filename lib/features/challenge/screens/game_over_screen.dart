import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/figurina_card.dart';
import '../../../../shared/widgets/print_texture.dart';
import '../../../../shared/widgets/stamp_badge.dart';
import '../../../../shared/widgets/sticker_button.dart';

String replayRouteFor(GameResult? result) {
  if (result == null) return '/challenge';
  final String type = result.gameType.toLowerCase();
  if (type.startsWith('quiz')) return '/challenge/quiz';
  if (type.contains('push')) return '/challenge/pushup';
  if (type.contains('food')) return '/challenge/foodcatch';
  return '/challenge';
}

/// /challenge/game-over — the signature moment: "la figurina esce dalla bustina".
/// Passed run: pack shrinks away, FigurinaCard.reveal rises with a 4° settle,
/// score delta counts up, tier-up adds an old-vs-new comparison + paper confetti.
/// Failed run: compact stamp result. Reduced motion: crossfade, no confetti.
class GameOverScreen extends ConsumerStatefulWidget {
  final GameResult? result;

  const GameOverScreen({super.key, this.result});

  @override
  ConsumerState<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends ConsumerState<GameOverScreen>
    with SingleTickerProviderStateMixin {
  UserProfile? _profile;
  AnimationController? _revealController;
  bool _revealStarted = false;

  bool get _passed =>
      widget.result != null &&
      (widget.result!.scoreIncrement > 0 || widget.result!.tierUpgraded);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only safe to read after initState.
    if (_revealStarted || !_passed) return;
    _revealStarted = true;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!reduceMotion) {
      _revealController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1000),
      )..forward();
    }
  }

  @override
  void dispose() {
    _revealController?.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final UserProfile profile =
          await ref.read(storageServiceProvider).loadProfile();
      if (mounted) setState(() => _profile = profile);
    } catch (_) {
      // Local fallback: card still reveals with a neutral name/score.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? colors.notte : colors.paper;
    final ink = isDark ? colors.notteText : colors.ink;
    final inkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;
    final GameResult? result = widget.result;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text('Risultato'),
        automaticallyImplyLeading: false,
        backgroundColor: bg,
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: PrintTexture(
              color: ink,
              spacing: 16,
              dotRadius: 0.8,
              opacity: isDark ? 0.03 : 0.04,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.spaceXL,
                DesignTokens.spaceL,
                DesignTokens.spaceXL,
                DesignTokens.spaceXL,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: result == null
                    ? _MissingResultState(ink: ink, inkSoft: inkSoft)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _ResultHeader(result: result, ink: ink, inkSoft: inkSoft),
                          const SizedBox(height: DesignTokens.spaceL),
                          if (_passed)
                            _RevealSection(
                              result: result,
                              profile: _profile,
                              controller: _revealController,
                            )
                          else
                            _FailState(result: result, ink: ink, inkSoft: inkSoft),
                          if (result.tierUpgraded) ...<Widget>[
                            const SizedBox(height: DesignTokens.spaceL),
                            _TierComparison(result: result),
                          ],
                          const SizedBox(height: DesignTokens.spaceXL),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: StickerButton(
                                  label: 'Rigioca',
                                  variant: StickerButtonVariant.outlined,
                                  leadingIcon: Icons.refresh,
                                  onPressed: () =>
                                      context.go(replayRouteFor(result)),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.spaceM),
                              Expanded(
                                child: StickerButton(
                                  label: 'Torna alle sfide',
                                  leadingIcon: Icons.arrow_back,
                                  onPressed: () => context.go('/challenge'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header: game-type stamp + big result headline + score delta count-up.
class _ResultHeader extends StatelessWidget {
  final GameResult result;
  final Color ink;
  final Color inkSoft;

  const _ResultHeader({
    required this.result,
    required this.ink,
    required this.inkSoft,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = useReducedMotion(context);
    final int increment = result.scoreIncrement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: StampBadge(
            label: result.gameType.toUpperCase(),
            variant: increment > 0 ? StampVariant.ocra : StampVariant.neutral,
          ),
        ),
        const SizedBox(height: DesignTokens.spaceM),
        Text(
          result.scoreIncrement > 0 || result.tierUpgraded
              ? 'Risultato stampato!'
              : 'Puoi fare di meglio!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontDisplay,
            fontSize: DesignTokens.fontSizeDisplayM,
            height: 1.05,
            color: result.scoreIncrement > 0 || result.tierUpgraded
                ? ink
                : inkSoft,
          ),
        ),
        if (increment > 0) ...<Widget>[
          const SizedBox(height: DesignTokens.spaceS),
          Center(
            child: reduceMotion
                ? Text(
                    '+$increment punti',
                    style: TextStyle(
                      fontFamily: DesignTokens.fontBody,
                      fontSize: DesignTokens.fontSizeBodyL,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  )
                : TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: increment),
                    duration: DesignTokens.animCountUp,
                    curve: DesignTokens.easeOutCubic,
                    builder: (BuildContext _, int v, __) => Text(
                      '+$v punti',
                      style: TextStyle(
                        fontFamily: DesignTokens.fontDisplay,
                        fontSize: DesignTokens.fontSizeHeadlineL,
                        height: 1.0,
                        color: ink,
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

/// The reveal: bustina shrinks away, FigurinaCard.reveal rises with 4° settle.
class _RevealSection extends StatelessWidget {
  final GameResult result;
  final UserProfile? profile;
  final AnimationController? controller;

  const _RevealSection({
    required this.result,
    required this.profile,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final String name = profile?.playerName.isNotEmpty == true
        ? profile!.playerName
        : 'Campione';
    final int score = profile?.totalScore ?? result.score;

    final Widget card = Semantics(
      label: 'La tua nuova figurina: $name, $score punti',
      child: FigurinaCard.reveal(
        name: name,
        score: score,
        tier: result.newTier,
        photoUrl: profile?.profileImageUrl.isNotEmpty == true
            ? profile!.profileImageUrl
            : null,
        editionNumber: 'N. ${_editionNumber(result.gameType)}',
      ),
    );

    final bool reduceMotion = useReducedMotion(context) || controller == null;
    if (reduceMotion) {
      // Reduced motion: plain crossfade-free static card.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceS),
        child: card,
      );
    }

    return AnimatedBuilder(
      animation: controller!,
      builder: (BuildContext _, Widget? __) {
        final double t = controller!.value;
        // Pack leaves during [0, 0.2]; card rises during [0.2, 0.62].
        final double packT = (t / 0.2).clamp(0.0, 1.0);
        final double cardT = ((t - 0.2) / 0.42).clamp(0.0, 1.0);
        final double eased = DesignTokens.easeOutCubic.transform(cardT);

        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (packT < 1)
              Opacity(
                opacity: 1 - packT,
                child: Transform.scale(
                  scale: 1 - 0.06 * packT,
                  child: const _BustinaProp(),
                ),
              ),
            Opacity(
              opacity: eased,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translate(0.0, 40 * (1 - eased))
                  ..rotateZ((4 * 3.1415926535 / 180) * (1 - eased)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: DesignTokens.spaceS),
                  child: card,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Edition tab reflects how many runs happened; deterministic from game type.
  int _editionNumber(String gameType) =>
      100 + (gameType.hashCode.abs() % 900);
}

/// Simplified foil-pack prop used only during the tear-away moment.
class _BustinaProp extends StatelessWidget {
  const _BustinaProp();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wrapper = isDark ? colors.notteRaised : colors.ocra;
    final ink = isDark ? colors.notteText : colors.ink;

    return Container(
      width: 160,
      height: 220,
      decoration: BoxDecoration(
        color: wrapper,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        border: Border.all(color: ink, width: 2.5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (isDark ? Colors.black : colors.paperDeep).withOpacity(0.8),
            offset: const Offset(0, 2),
            blurRadius: 0,
          ),
          BoxShadow(
            color: (isDark ? Colors.black : colors.ink).withOpacity(0.14),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.auto_awesome, size: 48, color: ink),
          const SizedBox(height: DesignTokens.spaceS),
          Text(
            'BUSTINA',
            style: TextStyle(
              fontFamily: DesignTokens.fontDisplay,
              fontSize: DesignTokens.fontSizeTitleL,
              letterSpacing: 1.5,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Failed run: compact stamp result, no pack reveal.
class _FailState extends StatelessWidget {
  final GameResult result;
  final Color ink;
  final Color inkSoft;

  const _FailState({
    required this.result,
    required this.ink,
    required this.inkSoft,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(DesignTokens.spaceXXL),
        decoration: BoxDecoration(
          color: isDark ? colors.notteSurface : colors.card,
          borderRadius: BorderRadius.circular(DesignTokens.radiusL),
          border: Border.all(color: isDark ? colors.notteOutline : colors.ink, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StampBadge(
              label: 'RISULTATO',
              variant: StampVariant.neutral,
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.spaceL,
                vertical: DesignTokens.spaceS,
              ),
            ),
            const SizedBox(height: DesignTokens.spaceL),
            Text(
              '${result.score}',
              style: TextStyle(
                fontFamily: DesignTokens.fontDisplay,
                fontSize: DesignTokens.fontSizeDisplayL,
                height: 1.0,
                color: ink,
              ),
            ),
            const SizedBox(height: DesignTokens.spaceS),
            Text(
              'punti totali — ${result.gameType}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeBodyL,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: inkSoft,
              ),
            ),
            const SizedBox(height: DesignTokens.spaceM),
            Text(
              'Ritenta: una partita non riuscita non costa nulla.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeBodyM,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tier-up: old vs new figurina comparison, celebratory, never shaming.
class _TierComparison extends StatelessWidget {
  final GameResult result;

  const _TierComparison({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final ink = isDark ? colors.notteText : colors.ink;
    final inkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;

    Widget tierCard(BodyTier tier, String caption) {
      return Column(
        children: <Widget>[
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(DesignTokens.radiusM),
              border: Border.all(color: border, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.spaceS),
              child: Image.asset(
                tier.assetPath,
                fit: BoxFit.contain,
                cacheWidth: 256,
                errorBuilder: (_, __, ___) => Icon(Icons.person, size: 48, color: ink),
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.spaceS),
          StampBadge(label: caption, variant: StampVariant.neutral),
          const SizedBox(height: DesignTokens.spaceXS),
          Text(
            tier.label,
            style: TextStyle(
              fontFamily: DesignTokens.fontDisplay,
              fontSize: DesignTokens.fontSizeTitleL,
              color: ink,
            ),
          ),
        ],
      );
    }

    return Column(
      children: <Widget>[
        Center(
          child: const StampBadge(
            label: 'NUOVA FIGURINA!',
            variant: StampVariant.ocra,
          ),
        ),
        const SizedBox(height: DesignTokens.spaceM),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            tierCard(result.oldTier, 'PRIMA'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceL),
              child: Icon(Icons.arrow_forward, size: 28, color: inkSoft),
            ),
            tierCard(result.newTier, 'ORA'),
          ],
        ),
      ],
    );
  }
}

/// Graceful fallback when the route arrived without a GameResult.
class _MissingResultState extends StatelessWidget {
  final Color ink;
  final Color inkSoft;

  const _MissingResultState({required this.ink, required this.inkSoft});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: DesignTokens.spaceXXL),
        Center(
          child: Text(
            'Nessun risultato da mostrare',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: DesignTokens.fontDisplay,
              fontSize: DesignTokens.fontSizeHeadlineL,
              color: ink,
            ),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceS),
        Text(
          'Torna alle sfide e prova di nuovo.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeBodyL,
            fontWeight: FontWeight.w500,
            color: inkSoft,
          ),
        ),
        const SizedBox(height: DesignTokens.spaceXL),
        StickerButton(
          label: 'Torna alle sfide',
          leadingIcon: Icons.arrow_back,
          onPressed: () => context.go('/challenge'),
        ),
      ],
    );
  }
}