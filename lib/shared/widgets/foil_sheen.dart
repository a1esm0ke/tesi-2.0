import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Animated diagonal foil sweep — runs once on reveal/tilt.
/// Under reduced motion, shows static shine or nothing.
class FoilSheen extends StatefulWidget {
  final bool enabled;
  final Duration duration;
  final Color color;
  final double opacity;
  final Curve curve;

  const FoilSheen({
    super.key,
    required this.enabled,
    this.duration = DesignTokens.animReveal,
    this.color = DesignTokens.card,
    this.opacity = 0.28,
    this.curve = DesignTokens.easeOutCubic,
  });

  @override
  State<FoilSheen> createState() => _FoilSheenState();
}

class _FoilSheenState extends State<FoilSheen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    if (widget.enabled) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant FoilSheen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) => CustomPaint(
        painter: _FoilPainter(
          progress: _animation.value,
          color: widget.color.withOpacity(widget.opacity),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _FoilPainter extends CustomPainter {
  final double progress;
  final Color color;

  _FoilPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withOpacity(0),
          color,
          color.withOpacity(0),
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: _FoilGradientTransform(progress),
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _FoilPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _FoilGradientTransform extends GradientTransform {
  final double progress;
  const _FoilGradientTransform(this.progress);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = bounds.width * 1.5 * progress;
    final dy = bounds.height * 1.5 * progress;
    return Matrix4.translationValues(dx - bounds.width * 0.75, dy - bounds.height * 0.75, 0);
  }
}

/// Static foil band for Grosso tier (no animation, just visual).
class FoilBands extends StatelessWidget {
  final int bandCount;
  final double bandHeight;
  final double gap;

  const FoilBands({
    super.key,
    this.bandCount = 3,
    this.bandHeight = 2,
    this.gap = 8,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final foilColor = colors?.ocraLight ?? DesignTokens.ocraLight;

    return Column(
      children: List.generate(bandCount, (i) => Container(
        height: bandHeight,
        margin: EdgeInsets.only(bottom: i < bandCount - 1 ? gap : 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              foilColor.withOpacity(0.15),
              foilColor.withOpacity(0.35),
              foilColor.withOpacity(0.15),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      )),
    );
  }
}