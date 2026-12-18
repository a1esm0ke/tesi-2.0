import 'dart:async';
import 'dart:math';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/services/score_engine.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/print_texture.dart';
import '../../../../shared/widgets/sticker_button.dart';

/// /challenge/pushup — Push-Up Challenge.
/// Azzurro ink arena, scoreboard HUD, 15 ink plates, die-cut sticker target.
/// Game rules unchanged: 15 taps in 30s, target respawns every tap with a 3s window.
class PushUpGameScreen extends ConsumerStatefulWidget {
  const PushUpGameScreen({super.key});

  @override
  ConsumerState<PushUpGameScreen> createState() => _PushUpGameScreenState();
}

class _PushUpGameScreenState extends ConsumerState<PushUpGameScreen> {
  static const int _gameDuration = 30;
  static const int _targetPushUps = 15;
  static const double _targetSize = 100;

  int _timeLeft = _gameDuration;
  int _pushUpCount = 0;
  bool _isPlaying = false;
  bool _gameEnded = false;
  bool _canTap = false;
  bool _cooldownActive = false;
  String _cooldownText = '';
  Offset _buttonPosition = Offset.zero;
  Size _fieldSize = Size.zero;
  Timer? _gameTimer;
  Timer? _buttonTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _resetState();
    _checkCooldown();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _buttonTimer?.cancel();
    super.dispose();
  }

  void _resetState() {
    _timeLeft = _gameDuration;
    _pushUpCount = 0;
    _isPlaying = false;
    _gameEnded = false;
    _canTap = false;
    _buttonPosition = Offset.zero;
  }

  bool _checkCooldown() {
    final storage = ref.read(storageServiceProvider);
    final DateTime? last = DateTime.tryParse(storage.getLastMiniGameTime());
    if (last != null) {
      final Duration diff = DateTime.now().difference(last);
      if (diff.inHours < 24) {
        final int minutes =
            max(0, (const Duration(hours: 24) - diff).inMinutes);
        _cooldownActive = true;
        _cooldownText = '${minutes ~/ 60}h ${minutes % 60}m';
        return true;
      }
    }
    _cooldownActive = false;
    _cooldownText = '';
    return false;
  }

  void _startGame() {
    if (_isPlaying) return;
    if (_checkCooldown()) {
      setState(() {});
      return;
    }
    _gameTimer?.cancel();
    _buttonTimer?.cancel();
    setState(() {
      _resetState();
      _isPlaying = true;
    });
    _spawnButton();

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted || !_isPlaying || _gameEnded) {
        timer.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        setState(() => _timeLeft = 0);
        _endGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _spawnButton() {
    if (!_isPlaying || _gameEnded) return;

    final double maxX = max(0, _fieldSize.width - _targetSize - 16);
    final double maxY = max(0, _fieldSize.height - _targetSize - 16);

    setState(() {
      _buttonPosition = Offset(
        _random.nextDouble() * maxX + 8,
        _random.nextDouble() * maxY + 8,
      );
      _canTap = true;
    });

    _buttonTimer?.cancel();
    _buttonTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _canTap && _isPlaying && !_gameEnded) {
        _spawnButton();
      }
    });
  }

  void _onButtonTap() {
    if (!_canTap || _gameEnded) return;

    HapticFeedback.selectionClick();
    setState(() {
      _canTap = false;
      _pushUpCount++;
    });
    _buttonTimer?.cancel();

    if (_pushUpCount >= _targetPushUps) {
      _endGame(perfect: true);
    } else {
      _spawnButton();
    }
  }

  void _endGame({bool perfect = false}) {
    if (_gameEnded) return;
    _gameTimer?.cancel();
    _buttonTimer?.cancel();
    setState(() {
      _gameEnded = true;
      _isPlaying = false;
      _canTap = false;
    });
    _saveScore(perfect);
  }

  Future<void> _saveScore(bool perfect) async {
    try {
      final storage = ref.read(storageServiceProvider);
      final firestore = ref.read(firestoreServiceProvider);
      UserProfile profile = await storage.loadProfile();

      int increment = 0;
      if (perfect && _pushUpCount >= _targetPushUps) {
        increment = 1;
        profile = profile.copyWith(totalScore: profile.totalScore + 1);
      }

      await storage.saveProfile(profile);
      await firestore.updateProfile(profile);
      if (increment > 0) {
        await storage.setLastMiniGameTime(DateTime.now().toIso8601String());
      }

      if (mounted) {
        context.go('/challenge/game-over', extra: <String, GameResult>{
          'result': GameResult(
            gameType: 'Push-Up',
            score: _pushUpCount,
            scoreIncrement: increment,
            tierUpgraded: perfect &&
                ScoreEngine.getBodyTier(profile.totalScore - increment) !=
                    ScoreEngine.getBodyTier(profile.totalScore),
            oldTier: ScoreEngine.getBodyTier(profile.totalScore - increment),
            newTier: ScoreEngine.getBodyTier(profile.totalScore),
          ),
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Errore salvataggio: $e'),
            backgroundColor: DesignTokens.error,
          ),
        );
        context.go('/challenge');
      }
    }
  }

  Future<void> _confirmExit() async {
    if (!_isPlaying) {
      context.go('/challenge');
      return;
    }
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Uscire dalla sfida?'),
        content: const Text('La partita non verrà salvata.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Continua'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Esci'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _gameTimer?.cancel();
      _buttonTimer?.cancel();
      context.go('/challenge');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final arena = isDark ? colors!.notte : colors!.azzurro;
    final onArena = isDark ? colors.notteText : Colors.white;
    final hudBg = isDark ? colors.notteSurface : colors.card;
    final hudInk = isDark ? colors.notteText : colors.ink;
    final hudInkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;
    final hudBorder = isDark ? colors.notteOutline : colors.ink;
    final plateFill = isDark ? colors.ocraLight : colors.ocra;
    final plateInk = isDark ? colors.notte : colors.ink;
    final emptyPlate = onArena.withOpacity(0.45);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: arena,
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: PrintTexture(
                color: onArena,
                spacing: 14,
                dotRadius: 0.8,
                opacity: 0.06,
              ),
            ),
            SafeArea(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spaceL,
                      DesignTokens.spaceS,
                      DesignTokens.spaceL,
                      0,
                    ),
                    child: Row(
                      children: <Widget>[
                        StickerIconButton(
                          icon: Icons.close,
                          variant: StickerButtonVariant.outlined,
                          onPressed: _confirmExit,
                          semanticsLabel: 'Esci dalla sfida',
                        ),
                        const SizedBox(width: DesignTokens.spaceM),
                        Expanded(
                          child: Text(
                            'PUSH-UP CHALLENGE',
                            style: TextStyle(
                              fontFamily: DesignTokens.fontBody,
                              fontSize: DesignTokens.fontSizeLabelS,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              color: onArena,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceM),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.spaceL,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.spaceS,
                        vertical: DesignTokens.spaceM,
                      ),
                      decoration: BoxDecoration(
                        color: hudBg,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusM),
                        border: Border.all(color: hudBorder, width: 2),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: (isDark ? Colors.black : colors.paperDeep)
                                .withOpacity(0.6),
                            offset: const Offset(0, 2),
                            blurRadius: 0,
                          ),
                          BoxShadow(
                            color: (isDark ? Colors.black : colors.ink)
                                .withOpacity(0.14),
                            offset: const Offset(0, 8),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _HudCell(
                              label: 'TEMPO',
                              value: '$_timeLeft',
                              suffix: 's',
                              ink: hudInk,
                              inkSoft: hudInkSoft,
                            ),
                          ),
                          _HudDivider(color: hudInk),
                          Expanded(
                            child: _HudCell(
                              label: 'PUSH-UP',
                              value: '$_pushUpCount',
                              suffix: '/$_targetPushUps',
                              ink: hudInk,
                              inkSoft: hudInkSoft,
                            ),
                          ),
                          _HudDivider(color: hudInk),
                          Expanded(
                            child: _HudCell(
                              label: 'PREMIO',
                              value: '+1',
                              suffix: 'pt',
                              ink: hudInk,
                              inkSoft: hudInkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceM),
                  ExcludeSemantics(
                    child: Semantics(
                      label: 'Progresso: $_pushUpCount di $_targetPushUps',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.spaceL,
                        ),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List<Widget>.generate(
                            _targetPushUps,
                            (int i) => _InkPlate(
                              filled: i < _pushUpCount,
                              fill: plateFill,
                              ink: plateInk,
                              empty: emptyPlate,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints c) {
                        _fieldSize = Size(c.maxWidth, c.maxHeight);
                        final double maxX = max(0, c.maxWidth - _targetSize);
                        final double maxY = max(0, c.maxHeight - _targetSize);
                        final bool reduceMotion = useReducedMotion(context);

                        if (_isPlaying && _canTap && !_gameEnded) {
                          return Stack(
                            children: <Widget>[
                              Positioned(
                                left: _buttonPosition.dx.clamp(0.0, maxX),
                                top: _buttonPosition.dy.clamp(0.0, maxY),
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey<int>(_pushUpCount),
                                  tween: Tween<double>(begin: 0.7, end: 1),
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 180),
                                  curve: DesignTokens.easeOutCubic,
                                  builder: (BuildContext _, double v, Widget? child) =>
                                      Transform.scale(scale: v, child: child),
                                  child: _PushUpTarget(
                                    next: _pushUpCount + 1,
                                    total: _targetPushUps,
                                    fill: plateFill,
                                    ink: plateInk,
                                    card: isDark ? colors.notteRaised : colors.card,
                                    onTap: _onButtonTap,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        if (_cooldownActive && !_isPlaying && !_gameEnded) {
                          return Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(DesignTokens.spaceXL),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 480),
                                child: _CooldownState(
                                  onArena: onArena,
                                  cooldown: _cooldownText,
                                  onBack: _confirmExit,
                                ),
                              ),
                            ),
                          );
                        }

                        return Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(DesignTokens.spaceXL),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 480),
                              child: _gameEnded
                                  ? _SavingState(onArena: onArena)
                                  : _IntroState(
                                      onArena: onArena,
                                      target: _targetPushUps,
                                      duration: _gameDuration,
                                      onStart: _startGame,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scoreboard cell: labelSmall over Anton figures with suffix.
class _HudCell extends StatelessWidget {
  final String label;
  final String value;
  final String suffix;
  final Color ink;
  final Color inkSoft;

  const _HudCell({
    required this.label,
    required this.value,
    required this.suffix,
    required this.ink,
    required this.inkSoft,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeLabelS,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.88,
            color: inkSoft,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text(
              value,
              style: TextStyle(
                fontFamily: DesignTokens.fontDisplay,
                fontSize: DesignTokens.fontSizeHeadlineL,
                height: 1.1,
                color: ink,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
            const SizedBox(width: 2),
            Text(
              suffix,
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: inkSoft,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HudDivider extends StatelessWidget {
  final Color color;

  const _HudDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.5,
      height: 34,
      color: color.withOpacity(0.18),
    );
  }
}

/// One progress plate — 15 ink marks instead of a ring.
class _InkPlate extends StatelessWidget {
  final bool filled;
  final Color fill;
  final Color ink;
  final Color empty;

  const _InkPlate({
    required this.filled,
    required this.fill,
    required this.ink,
    required this.empty,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: DesignTokens.animPress,
      curve: DesignTokens.easeEnter,
      width: 16,
      height: 20,
      decoration: BoxDecoration(
        color: filled ? fill : Colors.transparent,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: filled ? ink : empty,
          width: 1.5,
        ),
      ),
    );
  }
}

/// Die-cut sticker target: card-stock ring, ink keyline, ocra fill.
class _PushUpTarget extends StatefulWidget {
  final int next;
  final int total;
  final Color fill;
  final Color ink;
  final Color card;
  final VoidCallback onTap;

  const _PushUpTarget({
    required this.next,
    required this.total,
    required this.fill,
    required this.ink,
    required this.card,
    required this.onTap,
  });

  @override
  State<_PushUpTarget> createState() => _PushUpTargetState();
}

class _PushUpTargetState extends State<_PushUpTarget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Push-up ${widget.next} di ${widget.total}',
      child: AnimatedContainer(
        duration: DesignTokens.animPress,
        curve: DesignTokens.easeEnter,
        transform: _pressed
            ? (Matrix4.identity()
              ..translate(0, 1)
              ..scale(0.96))
            : Matrix4.identity(),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: widget.card,
          shape: BoxShape.circle,
          border: Border.all(color: widget.ink, width: 2),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              offset: const Offset(0, 3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onTap,
            onHighlightChanged: (bool v) => setState(() => _pressed = v),
            child: Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                color: widget.fill,
                shape: BoxShape.circle,
                border: Border.all(color: widget.ink, width: 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.fitness_center, size: 24, color: widget.ink),
                  Text(
                    '${widget.next}',
                    style: TextStyle(
                      fontFamily: DesignTokens.fontDisplay,
                      fontSize: 28,
                      height: 1.05,
                      color: widget.ink,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  Text(
                    'TAP',
                    style: TextStyle(
                      fontFamily: DesignTokens.fontBody,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: widget.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cooldown state: mini-game already played in the last 24 hours.
class _CooldownState extends StatelessWidget {
  final Color onArena;
  final String cooldown;
  final VoidCallback onBack;

  const _CooldownState({
    required this.onArena,
    required this.cooldown,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.schedule, size: 72, color: onArena),
        const SizedBox(height: DesignTokens.spaceL),
        Text(
          'Mini-game in cooldown',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontDisplay,
            fontSize: DesignTokens.fontSizeDisplayM,
            height: 1.05,
            color: onArena,
          ),
        ),
        const SizedBox(height: DesignTokens.spaceS),
        Text(
          'Hai già giocato oggi. Torna tra $cooldown.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeBodyL,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: onArena.withOpacity(0.88),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceXL),
        StickerButton(
          label: 'Torna alle sfide',
          variant: StickerButtonVariant.outlined,
          leadingIcon: Icons.arrow_back,
          width: 240,
          onPressed: onBack,
        ),
      ],
    );
  }
}

/// Pre-game: sticker art, rules, primary start action.
class _IntroState extends StatelessWidget {
  final Color onArena;
  final int target;
  final int duration;
  final VoidCallback onStart;

  const _IntroState({
    required this.onArena,
    required this.target,
    required this.duration,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Image.asset(
          'assets/images/exercises/pushup.png',
          width: 140,
          height: 140,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.fitness_center, size: 120, color: onArena),
        ),
        const SizedBox(height: DesignTokens.spaceL),
        Text(
          'Push-Up Challenge',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontDisplay,
            fontSize: DesignTokens.fontSizeDisplayM,
            height: 1.05,
            color: onArena,
          ),
        ),
        const SizedBox(height: DesignTokens.spaceS),
        Text(
          'Tocca il bersaglio $target volte in $duration secondi.\n'
          'Il bersaglio cambia posto a ogni tap.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeBodyL,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: onArena.withOpacity(0.88),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceXL),
        StickerButton(
          label: 'Inizia',
          variant: StickerButtonVariant.secondary,
          leadingIcon: Icons.play_arrow,
          width: 220,
          onPressed: onStart,
        ),
      ],
    );
  }
}

/// Saving state shown for the instant before game-over reveal.
class _SavingState extends StatelessWidget {
  final Color onArena;

  const _SavingState({required this.onArena});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(onArena),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceL),
        Text(
          'Stampa del risultato…',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DesignTokens.fontBody,
            fontSize: DesignTokens.fontSizeBodyL,
            fontWeight: FontWeight.w600,
            color: onArena,
          ),
        ),
      ],
    );
  }
}
