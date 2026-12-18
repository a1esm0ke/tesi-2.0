import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:math' as math;

import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../shared/utils/motion.dart';
import 'foil_sheen.dart';
import 'print_texture.dart';
import 'progress_strip.dart';
import 'stamp_badge.dart';

/// Signature figurina card — collectible sticker album card.
/// Variants: hero (menu), compact (rivals, progress), reveal (game over).
/// Background: Azzurro field with halftone dots and radial print rays;
/// figurine render centered (3D vinyl look, die-cut Cartoncino keyline);
/// bottom plate Cartoncino with player name (Anton 24sp), tier badge, score strip;
/// top-right edition tab "N. 001".
/// Tier treatments:
/// - Magro = clean azzurro field
/// - Normale = azzurro + ocra rays
/// - Grosso = azzurro→ocra foil bands with animated sheen and embossed border.
/// Interactive tilt ±6° under finger drag with perspective (Matrix4) and foil parallax;
/// disabled when animations are off.
/// Semantics: one node reading "Figurina di {nome}, livello {tier}, {punti} punti".
class FigurinaCard extends StatefulWidget {
  final String name;
  final int score;
  final BodyTier tier;
  final FigurinaVariant variant;
  final String? photoUrl; // optional portrait for compact/hero
  final bool showTilt;
  final VoidCallback? onTap;
  final String? editionNumber;

  const FigurinaCard({
    super.key,
    required this.name,
    required this.score,
    required this.tier,
    this.variant = FigurinaVariant.hero,
    this.photoUrl,
    this.showTilt = true,
    this.onTap,
    this.editionNumber,
  });

  /// Hero variant for main menu (large, tilt + foil)
  factory FigurinaCard.hero({
    required String name,
    required int score,
    required BodyTier tier,
    String? photoUrl,
    bool showTilt = true,
    VoidCallback? onTap,
    String? editionNumber,
  }) => FigurinaCard(
        name: name,
        score: score,
        tier: tier,
        variant: FigurinaVariant.hero,
        photoUrl: photoUrl,
        showTilt: showTilt,
        onTap: onTap,
        editionNumber: editionNumber,
      );

  /// Compact variant for rivals list / progress
  factory FigurinaCard.compact({
    required String name,
    required int score,
    required BodyTier tier,
    String? photoUrl,
    VoidCallback? onTap,
  }) => FigurinaCard(
        name: name,
        score: score,
        tier: tier,
        variant: FigurinaVariant.compact,
        photoUrl: photoUrl,
        showTilt: false,
        onTap: onTap,
      );

  /// Reveal variant for game-over (celebrate pose, foil sweep)
  factory FigurinaCard.reveal({
    required String name,
    required int score,
    required BodyTier tier,
    String? photoUrl,
    VoidCallback? onTap,
    String? editionNumber,
  }) => FigurinaCard(
        name: name,
        score: score,
        tier: tier,
        variant: FigurinaVariant.reveal,
        photoUrl: photoUrl,
        showTilt: false,
        onTap: onTap,
        editionNumber: editionNumber,
      );

  @override
  State<FigurinaCard> createState() => _FigurinaCardState();
}

class _FigurinaCardState extends State<FigurinaCard> with SingleTickerProviderStateMixin {
  AnimationController? _foilController;
  Animation<double>? _foilAnimation;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    if (widget.variant == FigurinaVariant.reveal) {
      _foilController = AnimationController(
        vsync: this,
        duration: DesignTokens.animReveal,
      );
      _foilAnimation = CurvedAnimation(
        parent: _foilController!,
        curve: DesignTokens.easeOutCubic,
      );
      _foilController!.forward();
    }
  }

  @override
  void dispose() {
    _foilController?.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details, BuildContext context) {
    if (!widget.showTilt || useReducedMotion(context)) return;
    setState(() {
      _isDragging = true;
      final RenderBox box = context.findRenderObject() as RenderBox;
      _dragOffset = box.globalToLocal(details.globalPosition) - box.size.center(Offset.zero);
    });
  }

  void _onPanEnd(DragEndDetails details, BuildContext context) {
    if (!widget.showTilt || useReducedMotion(context)) return;
    setState(() {
      _isDragging = false;
      _dragOffset = Offset.zero;
    });
  }

  bool get _useReducedMotion => useReducedMotion(context);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? colors!.notteText : colors!.ink;
    final inkSoft = isDark ? colors.notteTextSoft : colors!.inkSoft;
    final azzurro = isDark ? colors.azzurroLight : colors!.azzurro;
    final ocra = isDark ? colors.ocraLight : colors!.ocra;
    final cardColor = isDark ? colors.notteSurface : colors!.card;
    final paperDeep = isDark ? colors.notteOutline : colors!.paperDeep;

    // Figurine asset path
    final String assetPath;
    if (widget.variant == FigurinaVariant.reveal) {
      assetPath = _celebrateAssetPath(widget.tier);
    } else {
      assetPath = _idleAssetPath(widget.tier);
    }

    // Card size per variant
    final double cardWidth;
    final double cardHeight;
    final double figurineSize;
    final double nameFontSize;

    switch (widget.variant) {
      case FigurinaVariant.hero:
        cardWidth = double.infinity;
        cardHeight = 420; // min 420dp on compact
        figurineSize = 280;
        nameFontSize = 24;
      case FigurinaVariant.compact:
        cardWidth = 200;
        cardHeight = 220;
        figurineSize = 120;
        nameFontSize = 16;
      case FigurinaVariant.reveal:
        cardWidth = double.infinity;
        cardHeight = 420;
        figurineSize = 280;
        nameFontSize = 24;
    }

    // Tilt transform
    Matrix4? tiltTransform;
    if (widget.showTilt && !_useReducedMotion && _isDragging) {
      final dx = (_dragOffset.dx / (cardWidth == double.infinity ? 360 : cardWidth / 2)).clamp(-1.0, 1.0);
      final dy = (_dragOffset.dy / (cardHeight / 2)).clamp(-1.0, 1.0);
      tiltTransform = Matrix4.identity()
        ..setEntry(3, 2, 0.001) // perspective
        ..rotateY(dx * 0.105) // ±6°
        ..rotateX(-dy * 0.105);
    }

    // Semantics label
    final tierLabel = switch (widget.tier) {
      BodyTier.lean => 'Magro',
      BodyTier.normal => 'Normale',
      BodyTier.heavy => 'Grosso',
      _ => 'Sconosciuto',
    };
    final semanticsLabel = 'Figurina di ${widget.name}, livello $tierLabel, ${widget.score} punti';

    Widget card = Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onPanUpdate: (d) => _onPanUpdate(d, context),
        onPanEnd: (d) => _onPanEnd(d, context),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: DesignTokens.animPress,
          curve: DesignTokens.easeEnter,
          transform: tiltTransform,
          width: cardWidth,
          height: cardHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Base card with field + rays + halftone
              Container(
                decoration: BoxDecoration(
                  color: azzurro,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                  border: Border.all(color: ink, width: 2.5),
                  boxShadow: [
                    // Card-stock bottom edge
                    BoxShadow(
                      color: paperDeep.withOpacity(0.8),
                      offset: const Offset(0, 2),
                      blurRadius: 0,
                    ),
                    // Soft ambient
                    BoxShadow(
                      color: (isDark ? Colors.black : ink).withOpacity(isDark ? 0.35 : 0.14),
                      offset: const Offset(0, 8),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusL - 2.5),
                  child: Stack(
                    children: [
                      // Halftone texture
                      PrintTexture(
                        color: isDark ? colors.notte : ink,
                        opacity: isDark ? 0.04 : 0.03,
                      ),
                      // Radial rays for Normale/Grosso
                      if (widget.tier != BodyTier.lean)
                        CustomPaint(
                          painter: _RadialRaysPainter(
                            color: widget.tier == BodyTier.heavy ? ocra : ocra.withOpacity(0.4),
                            center: Alignment.topCenter,
                          ),
                          size: Size.infinite,
                        ),
                      // Foil bands for Grosso
                      if (widget.tier == BodyTier.heavy)
                        Positioned.fill(
                          child: FoilBands(
                            bandCount: 3,
                            bandHeight: cardHeight * 0.08,
                            gap: cardHeight * 0.04,
                          ),
                        ),
                      // Foil sheen on reveal/tilt
                      if (widget.variant == FigurinaVariant.reveal ||
                          (widget.showTilt && _isDragging && !_useReducedMotion))
                        FoilSheen(
                          enabled: true,
                          color: cardColor,
                          opacity: 0.28,
                        ),
                    ],
                  ),
                ),
              ),

              // Figurine render (breaks slightly above top frame)
              Positioned(
                top: -figurineSize * 0.12,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: figurineSize,
                    height: figurineSize,
                    child: _FigurineImage(
                      assetPath: assetPath,
                      tier: widget.tier,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),

              // Edition tab top-right
              Positioned(
                top: -10,
                right: -10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
                    border: Border.all(color: cardColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? Colors.black : ink).withOpacity(0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    widget.editionNumber ?? 'N. 001',
                    style: TextStyle(
                      fontFamily: DesignTokens.fontBody,
                      fontSize: DesignTokens.fontSizeLabelS,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.88,
                      color: cardColor,
                    ),
                  ),
                ),
              ),

              // Bottom plate (Cartoncino) with name, tier badge, score
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: cardHeight * 0.35,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(DesignTokens.radiusL - 2.5),
                      bottomRight: Radius.circular(DesignTokens.radiusL - 2.5),
                    ),
                    border: Border(
                      top: BorderSide(color: ink, width: 1),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(DesignTokens.spaceL, DesignTokens.spaceM, DesignTokens.spaceL, DesignTokens.spaceM),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + optional photo
                      Row(
                        children: [
                          if (widget.photoUrl != null && widget.variant != FigurinaVariant.compact)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: ink, width: 1.5),
                                image: DecorationImage(
                                  image: NetworkImage(widget.photoUrl!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          else if (widget.variant == FigurinaVariant.compact)
                            const SizedBox(width: 32),
                          const SizedBox(width: DesignTokens.spaceS),
                          Expanded(
                            child: Text(
                              widget.name,
                              style: TextStyle(
                                fontFamily: DesignTokens.fontDisplay,
                                fontSize: nameFontSize,
                                fontWeight: FontWeight.w400,
                                height: 1.0,
                                color: ink,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.spaceS),
                      // Tier badge + score
                      Row(
                        children: [
                          _TierBadge(tier: widget.tier, isDark: isDark),
                          const Spacer(),
                          if (widget.variant == FigurinaVariant.compact)
                            CompactProgressStrip(score: widget.score, maxScore: _tierMax(widget.tier))
                          else
                            Text(
                              '${widget.score} pts',
                              style: TextStyle(
                                fontFamily: DesignTokens.fontBody,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                color: ink,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return card;
  }

  String _idleAssetPath(BodyTier tier) => 'assets/images/avatars/avatar_${_tierName(tier)}.png';
  String _celebrateAssetPath(BodyTier tier) => 'assets/images/avatars/figurina_${_tierName(tier)}_celebrate.png';
  String _tierName(BodyTier tier) => switch (tier) {
    BodyTier.lean => 'lean',
    BodyTier.normal => 'normal',
    BodyTier.heavy => 'heavy',
  };
  int _tierMax(BodyTier tier) => switch (tier) {
    BodyTier.lean => 100,
    BodyTier.normal => 500,
    BodyTier.heavy => 9999,
  };
}

/// Figurine image with die-cut keyline and graceful fallback.
class _FigurineImage extends StatelessWidget {
  final String assetPath;
  final BodyTier tier;
  final bool isDark;

  const _FigurineImage({
    required this.assetPath,
    required this.tier,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final keylineColor = isDark ? colors!.card : DesignTokens.card;

    return Image.asset(
      assetPath,
      fit: BoxFit.contain,
      cacheWidth: 512, // protect emulator memory
      errorBuilder: (context, error, stackTrace) => _FallbackFigurine(
        tier: tier,
        keylineColor: keylineColor,
        isDark: isDark,
      ),
    );
  }
}

/// Fallback when asset missing: draws a simple shaped silhouette with keyline.
class _FallbackFigurine extends StatelessWidget {
  final BodyTier tier;
  final Color keylineColor;
  final bool isDark;

  const _FallbackFigurine({
    required this.tier,
    required this.keylineColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final ink = isDark ? colors!.notteText : colors!.ink;

    Color bodyColor;
    switch (tier) {
      case BodyTier.lean:
        bodyColor = isDark ? colors.azzurroLight : DesignTokens.azzurro;
      case BodyTier.normal:
        bodyColor = isDark ? colors.azzurroLight.withOpacity(0.8) : DesignTokens.azzurro.withOpacity(0.85);
      case BodyTier.heavy:
        bodyColor = isDark ? colors.ocraLight : DesignTokens.ocra;
    }

    return CustomPaint(
      painter: _FigurineSilhouettePainter(
        bodyColor: bodyColor,
        keylineColor: keylineColor,
        tier: tier,
      ),
      size: Size.infinite,
    );
  }
}

class _FigurineSilhouettePainter extends CustomPainter {
  final Color bodyColor;
  final Color keylineColor;
  final BodyTier tier;

  _FigurineSilhouettePainter({
    required this.bodyColor,
    required this.keylineColor,
    required this.tier,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Simple stylized humanoid silhouette (head, torso, legs)
    final path = Path();
    final centerX = w / 2;

    // Head
    path.addOval(Rect.fromCircle(center: Offset(centerX, h * 0.18), radius: w * 0.18));
    // Torso
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - w * 0.18, h * 0.36, w * 0.36, h * 0.3),
      Radius.circular(w * 0.06),
    ));
    // Legs
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - w * 0.12, h * 0.66, w * 0.1, h * 0.28),
      Radius.circular(w * 0.04),
    ));
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX + w * 0.02, h * 0.66, w * 0.1, h * 0.28),
      Radius.circular(w * 0.04),
    ));

    // Arms (raised for celebrate)
    if (tier == BodyTier.heavy) {
      path.addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - w * 0.28, h * 0.3, w * 0.08, h * 0.25),
        Radius.circular(w * 0.04),
      ));
      path.addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + w * 0.2, h * 0.3, w * 0.08, h * 0.25),
        Radius.circular(w * 0.04),
      ));
    }

    // Fill
    canvas.drawPath(path, Paint()..color = bodyColor..style = PaintingStyle.fill);
    // Keyline
    canvas.drawPath(path, Paint()
      ..color = keylineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(covariant _FigurineSilhouettePainter old) =>
      old.bodyColor != bodyColor || old.keylineColor != keylineColor || old.tier != tier;
}

class _RadialRaysPainter extends CustomPainter {
  final Color color;
  final Alignment center;

  _RadialRaysPainter({required this.color, required this.center});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final cx = center.x * size.width;
    final cy = center.y * size.height;
    const int rayCount = 18;
    const double maxRadius = 1.5;

    for (int i = 0; i < rayCount; i++) {
      final angle = (i / rayCount) * 2 * 3.14159;
      final length = size.shortestSide * 0.6 * (0.4 + 0.6 * (i % 3) / 2);
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + length * math.cos(angle), cy + length * math.sin(angle)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialRaysPainter old) =>
      old.color != color || old.center != center;
}

/// Tier badge (Magro / Normale / Grosso)
class _TierBadge extends StatelessWidget {
  final BodyTier tier;
  final bool isDark;

  const _TierBadge({required this.tier, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;

    late String label;
    late Color bg;
    late Color fg;
    late Color border;

    switch (tier) {
      case BodyTier.lean:
        label = 'MAGRO';
        bg = isDark ? colors.azzurroLight.withOpacity(0.18) : DesignTokens.azzurro.withOpacity(0.12);
        fg = isDark ? colors.azzurroLight : DesignTokens.azzurro;
        border = isDark ? colors.azzurroLight : DesignTokens.azzurro;
      case BodyTier.normal:
        label = 'NORMALE';
        bg = isDark ? colors.ocraLight.withOpacity(0.18) : DesignTokens.ocra.withOpacity(0.12);
        fg = isDark ? colors.ocraLight : DesignTokens.ink;
        border = isDark ? colors.ocraLight : DesignTokens.ink;
      case BodyTier.heavy:
        label = 'GROSSO';
        bg = isDark ? colors.ocraLight : DesignTokens.ocra;
        fg = isDark ? colors.notte : DesignTokens.ink;
        border = isDark ? colors.ocraLight : DesignTokens.ink;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: DesignTokens.fontDisplay,
          fontSize: 10,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          color: fg,
        ),
      ),
    );
  }
}

enum FigurinaVariant {
  hero,
  compact,
  reveal,
}

