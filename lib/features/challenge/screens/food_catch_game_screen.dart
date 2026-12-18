import 'dart:async';
import 'dart:math';

import 'dart:async';
import 'dart:math';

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
import '../../../../shared/widgets/stamp_badge.dart';
import '../../../../shared/widgets/sticker_button.dart';

class FoodCatchGameScreen extends ConsumerStatefulWidget {
  const FoodCatchGameScreen({super.key});

  @override
  ConsumerState<FoodCatchGameScreen> createState() => _FoodCatchGameScreenState();
}

class _FoodCatchGameScreenState extends ConsumerState<FoodCatchGameScreen>
    with SingleTickerProviderStateMixin {
  static const int _gameDuration = 60;
  static const int _targetGoodFood = 5;
  static const Size _cartSize = Size(100, 80);
  static const Size _foodSize = Size(50, 50);
  static const double _spawnInterval = 1.5;
  static const double _fallSpeed = 3.0;

  int _timeLeft = _gameDuration;
  int _score = 0;
  int _goodCaught = 0;
  int _goodMissed = 0;
  int _goodSpawned = 0;
  bool _isPlaying = false;
  bool _gameEnded = false;
  bool _cooldownActive = false;
  String _cooldownText = '';
  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _physicsTimer;
  final Random _random = Random();
  List<FallingFood> _foodItems = <FallingFood>[];
  Offset _cartPosition = Offset.zero;
  Size _fieldSize = Size.zero;

  final List<String> _goodFoodAssets = <String>[
    'assets/images/exercises/good_food1.png',
    'assets/images/exercises/good_food2.png',
    'assets/images/exercises/good_food3.png',
    'assets/images/exercises/good_food4.png',
    'assets/images/exercises/good_food5.png',
  ];

  final List<String> _badFoodAssets = <String>[
    'assets/images/exercises/bad_food1.png',
    'assets/images/exercises/bad_food2.png',
    'assets/images/exercises/bad_food3.png',
    'assets/images/exercises/bad_food4.png',
    'assets/images/exercises/bad_food5.png',
  ];

  @override
  void initState() {
    super.initState();
    _initGame();
    _checkCooldown();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _physicsTimer?.cancel();
    super.dispose();
  }

  void _initGame() {
    _timeLeft = _gameDuration;
    _score = 0;
    _goodCaught = 0;
    _goodMissed = 0;
    _goodSpawned = 0;
    _isPlaying = false;
    _gameEnded = false;
    _foodItems.clear();
    _cartPosition = Offset.zero;
  }

  bool _checkCooldown() {
    final storage = ref.read(storageServiceProvider);
    final DateTime? last = DateTime.tryParse(storage.getLastMiniGameTime());
    if (last != null) {
      final Duration diff = DateTime.now().difference(last);
      if (diff.inHours < 24) {
        final int minutes = max(0, (const Duration(hours: 24) - diff).inMinutes);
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
    _spawnTimer?.cancel();
    _physicsTimer?.cancel();
    setState(() {
      _initGame();
      _isPlaying = true;
    });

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

    _spawnTimer = Timer.periodic(
        Duration(milliseconds: (_spawnInterval * 1000).round()), (Timer timer) {
      if (!mounted || !_isPlaying || _gameEnded) {
        timer.cancel();
        return;
      }
      _spawnFood();
    });

    _physicsTimer =
        Timer.periodic(const Duration(milliseconds: 16), (Timer timer) {
      if (!mounted || !_isPlaying || _gameEnded) {
        timer.cancel();
        return;
      }
      _updatePhysics();
    });
  }

  void _spawnFood() {
    if (!mounted || !_isPlaying || _gameEnded) return;

    final Size size = _fieldSize;
    final bool isGood = _goodSpawned < _targetGoodFood && _random.nextBool();

    if (isGood) _goodSpawned++;

    final FallingFood food = FallingFood(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      good: isGood,
      x: _random.nextDouble() * max(0, size.width - _foodSize.width),
      y: -_foodSize.height,
      speed: _fallSpeed + _random.nextDouble() * 2,
      assetPath: isGood
          ? _goodFoodAssets[_random.nextInt(_goodFoodAssets.length)]
          : _badFoodAssets[_random.nextInt(_badFoodAssets.length)],
    );

    setState(() => _foodItems.add(food));
  }

  void _updatePhysics() {
    if (!mounted || !_isPlaying || _gameEnded) return;
    final Size size = _fieldSize;
    final Rect cartRect = Rect.fromLTWH(
      _cartPosition.dx,
      _cartPosition.dy,
      _cartSize.width,
      _cartSize.height,
    );

    bool ended = false;
    final List<FallingFood> newItems = <FallingFood>[];

    for (final FallingFood food in _foodItems) {
      final double newY = food.y + food.speed;
      final Rect foodRect =
          Rect.fromLTWH(food.x, newY, _foodSize.width, _foodSize.height);

      if (foodRect.overlaps(cartRect)) {
        if (food.good) {
          _score += 10;
          _goodCaught++;
          if (_goodCaught >= _targetGoodFood) ended = true;
        } else {
          _score = max(0, _score - 5);
        }
        continue;
      } else if (newY > size.height) {
        if (food.good) {
          _goodMissed++;
          if (_goodCaught + _goodMissed >= _targetGoodFood) ended = true;
        }
        continue;
      } else {
        newItems.add(food.copyWith(y: newY));
      }
    }

    setState(() => _foodItems = newItems);
    if (ended) _endGame();
  }

  void _moveCart(double dx) {
    final double maxX = _fieldSize.width - _cartSize.width;
    final double newX = (_cartPosition.dx + dx).clamp(0.0, maxX);
    setState(() => _cartPosition = Offset(newX, _cartPosition.dy));
  }

  void _endGame() {
    if (_gameEnded) return;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _physicsTimer?.cancel();
    setState(() {
      _gameEnded = true;
      _isPlaying = false;
    });
    _saveScore();
  }

  Future<void> _saveScore() async {
    try {
      final storage = ref.read(storageServiceProvider);
      final firestore = ref.read(firestoreServiceProvider);
      UserProfile profile = await storage.loadProfile();

      int increment = 0;
      if (_goodCaught >= _targetGoodFood) {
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
            gameType: 'Food Catch',
            score: _score,
            scoreIncrement: increment,
            tierUpgraded: increment > 0 &&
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
      _spawnTimer?.cancel();
      _physicsTimer?.cancel();
      context.go('/challenge');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? colors.notte : colors.paper;
    final ink = isDark ? colors.notteText : colors.ink;
    final inkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;
    final sky = isDark ? colors.azzurroLight.withOpacity(0.18) : colors.azzurro.withOpacity(0.12);
    final field = isDark ? colors.notteSurface : colors.card;
    final fieldBorder = isDark ? colors.notteOutline : colors.ink;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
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
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  _fieldSize = Size(c.maxWidth, c.maxHeight - 200);
                  if (_cartPosition == Offset.zero) {
                    _cartPosition = Offset(
                      c.maxWidth / 2 - _cartSize.width / 2,
                      c.maxHeight - 250,
                    );
                  }

                  if (_cooldownActive && !_isPlaying && !_gameEnded) {
                    return _CooldownView(
                      ink: ink,
                      inkSoft: inkSoft,
                      cooldown: _cooldownText,
                      onBack: _confirmExit,
                    );
                  }

                  return Stack(
                    children: <Widget>[
                      // Sky band
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 120,
                        child: Container(
                          decoration: BoxDecoration(
                            color: sky,
                            border: Border(
                              bottom: BorderSide(color: fieldBorder, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                      // Play field
                      Positioned(
                        top: 120,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          color: field,
                          child: Stack(
                            children: <Widget>[
                              // Falling foods
                              ..._foodItems.map((FallingFood food) => Positioned(
                                    left: food.x,
                                    top: food.y + 120,
                                    child: _FoodSticker(
                                      assetPath: food.assetPath,
                                      good: food.good,
                                      size: _foodSize,
                                    ),
                                  )),
                              // Cart catcher
                              Positioned(
                                left: _cartPosition.dx,
                                top: _cartPosition.dy + 120,
                                child: GestureDetector(
                                  onHorizontalDragUpdate: (DragUpdateDetails d) =>
                                      _moveCart(d.delta.dx),
                                  child: Image.asset(
                                    'assets/images/cart.png',
                                    width: _cartSize.width,
                                    height: _cartSize.height,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: _cartSize.width,
                                      height: _cartSize.height,
                                      decoration: BoxDecoration(
                                        color: fieldBorder,
                                        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                                      ),
                                      child: Icon(Icons.shopping_basket,
                                          color: field, size: 40),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // HUD scoreboard strip
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          child: Padding(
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
                                  child: _HudCell(
                                    label: 'TEMPO',
                                    value: '$_timeLeft',
                                    suffix: 's',
                                    ink: ink,
                                    inkSoft: inkSoft,
                                  ),
                                ),
                                _HudDivider(color: ink),
                                Expanded(
                                  child: _HudCell(
                                    label: 'BUONI',
                                    value: '$_goodCaught',
                                    suffix: '/$_targetGoodFood',
                                    ink: ink,
                                    inkSoft: inkSoft,
                                  ),
                                ),
                                _HudDivider(color: ink),
                                Expanded(
                                  child: _HudCell(
                                    label: 'PUNTEGGIO',
                                    value: '$_score',
                                    suffix: '',
                                    ink: ink,
                                    inkSoft: inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Intro / Result overlay
                      if (!_isPlaying && !_gameEnded)
                        _IntroView(
                          ink: ink,
                          inkSoft: inkSoft,
                          field: field,
                          fieldBorder: fieldBorder,
                          target: _targetGoodFood,
                          duration: _gameDuration,
                          onStart: _startGame,
                        )
                      else if (_gameEnded)
                        _ResultView(
                          ink: ink,
                          inkSoft: inkSoft,
                          field: field,
                          fieldBorder: fieldBorder,
                          goodCaught: _goodCaught,
                          goodMissed: _goodMissed,
                          score: _score,
                          target: _targetGoodFood,
                          onReplay: _startGame,
                          onExit: () => context.go('/challenge'),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// HUD cell: labelSmall over Anton figures with suffix.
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

/// Die-cut food sticker with silhouette cue (not just colour).
class _FoodSticker extends StatelessWidget {
  final String assetPath;
  final bool good;
  final Size size;

  const _FoodSticker({
    required this.assetPath,
    required this.good,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = good
        ? (isDark ? colors.verdeLight : colors.verde)
        : (isDark ? colors.rossoLight : colors.rosso);

    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.asset(
          assetPath,
          width: size.width,
          height: size.height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              color: borderColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              good ? Icons.eco : Icons.fastfood,
              color: borderColor,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

/// Cooldown view with StampBadge.
class _CooldownView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final String cooldown;
  final VoidCallback onBack;

  const _CooldownView({
    required this.ink,
    required this.inkSoft,
    required this.cooldown,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spaceXXL),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(DesignTokens.radiusL),
              border: Border.all(color: border, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                StampBadge(
                  label: 'Disponibile tra $cooldown',
                  variant: StampVariant.neutral,
                  rotationDegrees: -2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.spaceL,
                    vertical: DesignTokens.spaceM,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceL),
                Text(
                  'Mini-game in cooldown',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontDisplay,
                    fontSize: DesignTokens.fontSizeDisplayM,
                    height: 1.05,
                    color: ink,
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
                    color: inkSoft,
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
            ),
          ),
        ),
      ),
    );
  }
}

/// Intro view with paper quiz card style.
class _IntroView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final Color field;
  final Color fieldBorder;
  final int target;
  final int duration;
  final VoidCallback onStart;

  const _IntroView({
    required this.ink,
    required this.inkSoft,
    required this.field,
    required this.fieldBorder,
    required this.target,
    required this.duration,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                'assets/images/exercises/good_food1.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.restaurant, size: 100, color: ink),
              ),
              const SizedBox(height: DesignTokens.spaceL),
              Text(
                'Food Catch',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: DesignTokens.fontDisplay,
                  fontSize: DesignTokens.fontSizeDisplayM,
                  height: 1.05,
                  color: ink,
                ),
              ),
              const SizedBox(height: DesignTokens.spaceS),
              Text(
                'Raccogli $target cibi sani\ne evita quelli cattivi in $duration secondi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: DesignTokens.fontBody,
                  fontSize: DesignTokens.fontSizeBodyL,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: inkSoft,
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
          ),
        ),
      ),
    );
  }
}

/// Result view with stamp result.
class _ResultView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final Color field;
  final Color fieldBorder;
  final int goodCaught;
  final int goodMissed;
  final int score;
  final int target;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  const _ResultView({
    required this.ink,
    required this.inkSoft,
    required this.field,
    required this.fieldBorder,
    required this.goodCaught,
    required this.goodMissed,
    required this.score,
    required this.target,
    required this.onReplay,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final passed = goodCaught >= target;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spaceXXL),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(DesignTokens.radiusL),
              border: Border.all(color: border, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                StampBadge(
                  label: passed ? 'COMPLETATO' : 'RISULTATO',
                  variant: passed ? StampVariant.verde : StampVariant.neutral,
                  rotationDegrees: -2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.spaceL,
                    vertical: DesignTokens.spaceM,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceL),
                Text(
                  passed ? 'Ottimo!' : 'Puoi fare di meglio!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontDisplay,
                    fontSize: DesignTokens.fontSizeDisplayM,
                    height: 1.05,
                    color: passed ? ink : inkSoft,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceS),
                Text(
                  'Catturati: $goodCaught | Persi: $goodMissed | Punteggio: $score',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontBody,
                    fontSize: DesignTokens.fontSizeBodyL,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                    color: inkSoft,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceXL),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: StickerButton(
                        label: 'Rigioca',
                        variant: StickerButtonVariant.outlined,
                        leadingIcon: Icons.refresh,
                        onPressed: onReplay,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceM),
                    Expanded(
                      child: StickerButton(
                        label: 'Torna alle sfide',
                        leadingIcon: Icons.arrow_back,
                        onPressed: onExit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FallingFood {
  final String id;
  final bool good;
  final double x;
  final double y;
  final double speed;
  final String assetPath;

  FallingFood({
    required this.id,
    required this.good,
    required this.x,
    required this.y,
    required this.speed,
    required this.assetPath,
  });

  FallingFood copyWith({
    String? id,
    bool? good,
    double? x,
    double? y,
    double? speed,
    String? assetPath,
  }) =>
      FallingFood(
        id: id ?? this.id,
        good: good ?? this.good,
        x: x ?? this.x,
        y: y ?? this.y,
        speed: speed ?? this.speed,
        assetPath: assetPath ?? this.assetPath,
      );
}