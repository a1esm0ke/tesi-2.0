import 'package:flutter/material.dart';
import '../../core/theme/design_tokens.dart';

/// Halftone dot pattern painter — subtle paper texture.
/// Cheap: draws once per frame; wrap in [RepaintBoundary] when used on large areas.
class PrintTexturePainter extends CustomPainter {
  final Color color;
  final double dotRadius;
  final double spacing;
  final double opacity;

  const PrintTexturePainter({
    this.color = DesignTokens.ink,
    this.dotRadius = 0.6,
    this.spacing = 12,
    this.opacity = 0.03,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.fill;

    final cols = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;

    for (int i = 0; i < cols; i++) {
      for (int j = 0; j < rows; j++) {
        final cx = i * spacing + (j.isEven ? spacing / 2 : 0);
        final cy = j * spacing;
        if (cx < size.width && cy < size.height) {
          canvas.drawCircle(Offset(cx, cy), dotRadius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant PrintTexturePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dotRadius != dotRadius ||
      oldDelegate.spacing != spacing ||
      oldDelegate.opacity != opacity;
}

/// Wrapper widget for convenience.
class PrintTexture extends StatelessWidget {
  final Widget? child;
  final Color color;
  final double dotRadius;
  final double spacing;
  final double opacity;

  const PrintTexture({
    super.key,
    this.child,
    this.color = DesignTokens.ink,
    this.dotRadius = 0.6,
    this.spacing = 12,
    this.opacity = 0.03,
  });

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          painter: PrintTexturePainter(
            color: color,
            dotRadius: dotRadius,
            spacing: spacing,
            opacity: opacity,
          ),
          size: Size.infinite,
          child: child,
        ),
      );
}
