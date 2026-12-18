import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Material button themed as a die-cut sticker label.
/// 52dp tall, 14dp radius, 2dp ink border, 2dp bottom edge feel,
/// Archivo 800 uppercase 14sp, 0.06em tracking.
/// Variants: primary, secondary, outlined, danger, text.
/// Loading: inline 18dp spinner replaces leading icon, label stays.
/// Disabled: 38% opacity with still-legible text, no press shift.
class StickerButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final StickerButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool fullWidth;
  final double? width;

  const StickerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = StickerButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.fullWidth = false,
    this.width,
  });

  @override
  State<StickerButton> createState() => _StickerButtonState();
}

class _StickerButtonState extends State<StickerButton> with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.onPressed != null && !widget.isLoading;

    // Resolve colors per variant
    late Color bg;
    late Color fg;
    late Color borderColor;
    late Color pressedBg;

    switch (widget.variant) {
      case StickerButtonVariant.primary:
        bg = isDark ? colors!.azzurroLight : colors!.azzurro;
        fg = isDark ? colors.notte : Colors.white;
        borderColor = isDark ? colors.azzurroLight : colors.azzurro;
        pressedBg = isDark ? colors.azzurroLight.withOpacity(0.8) : DesignTokens.azzurroDeep;
      case StickerButtonVariant.secondary:
        bg = isDark ? colors!.ocraLight : colors!.ocra;
        fg = isDark ? colors.notte : colors.ink;
        borderColor = isDark ? colors.ocraLight : colors.ink;
        pressedBg = isDark ? colors.ocraLight.withOpacity(0.8) : colors.ocra.withOpacity(0.85);
      case StickerButtonVariant.outlined:
        bg = isDark ? colors!.notteSurface : colors!.card;
        fg = isDark ? colors.notteText : colors.ink;
        borderColor = isDark ? colors.notteOutline : colors.ink;
        pressedBg = isDark ? colors.notteRaised : DesignTokens.paperDeep;
      case StickerButtonVariant.danger:
        bg = isDark ? colors!.rossoLight : colors!.rosso;
        fg = isDark ? colors.notte : Colors.white;
        borderColor = isDark ? colors.rossoLight : colors.rosso;
        pressedBg = isDark ? colors.rossoLight.withOpacity(0.8) : DesignTokens.rossoDeep;
      case StickerButtonVariant.text:
        bg = Colors.transparent;
        fg = isDark ? colors!.notteText : colors!.ink;
        borderColor = Colors.transparent;
        pressedBg = isDark ? colors.notteText.withOpacity(0.1) : colors.ink.withOpacity(0.1);
    }

    final double opacity = enabled ? 1.0 : 0.38;
    final Color effectiveBg = _pressed ? pressedBg : bg;
    final Color effectiveFg = fg.withOpacity(opacity);
    final Color effectiveBorder = borderColor.withOpacity(opacity);

    Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: AnimatedContainer(
        duration: DesignTokens.animPress,
        curve: DesignTokens.easeEnter,
        height: 52,
        width: widget.fullWidth ? double.infinity : widget.width,
        transform: _pressed ? (Matrix4.identity()..translate(0, 1)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          border: Border.all(color: effectiveBorder, width: 2),
          boxShadow: [
            // Card-stock bottom edge
            BoxShadow(
              color: (isDark ? Colors.black : colors.paperDeep).withOpacity(0.6),
              offset: const Offset(0, 2),
              blurRadius: 0,
            ),
            // Soft ambient
            BoxShadow(
              color: (isDark ? Colors.black : colors.ink).withOpacity(0.14),
              offset: const Offset(0, 8),
              blurRadius: 18,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(DesignTokens.radiusM),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isLoading)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(effectiveFg),
                        ),
                      )
                    else if (widget.leadingIcon != null)
                      Icon(widget.leadingIcon, size: 20, color: effectiveFg),
                    if (widget.leadingIcon != null || widget.isLoading) const SizedBox(width: 8),
                    // Flexible: long labels ellipsize instead of overflowing narrow buttons.
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: DesignTokens.fontBody,
                          fontSize: DesignTokens.fontSizeLabelL,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.84,
                          color: effectiveFg,
                        ),
                      ),
                    ),
                    if (widget.trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      Icon(widget.trailingIcon, size: 20, color: effectiveFg),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return button;
  }
}

enum StickerButtonVariant {
  primary,
  secondary,
  outlined,
  danger,
  text,
}

/// Small icon-only sticker button (48dp hit target).
class StickerIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final StickerButtonVariant variant;
  final String? tooltip;
  final String? semanticsLabel;

  const StickerIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = StickerButtonVariant.primary,
    this.tooltip,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null;

    late Color bg;
    late Color fg;
    late Color borderColor;

    switch (variant) {
      case StickerButtonVariant.primary:
        bg = isDark ? colors!.azzurroLight : colors!.azzurro;
        fg = isDark ? colors.notte : Colors.white;
        borderColor = isDark ? colors.azzurroLight : colors.azzurro;
      case StickerButtonVariant.secondary:
        bg = isDark ? colors!.ocraLight : colors!.ocra;
        fg = isDark ? colors.notte : colors.ink;
        borderColor = isDark ? colors.ocraLight : colors.ink;
      case StickerButtonVariant.outlined:
        bg = isDark ? colors!.notteSurface : colors!.card;
        fg = isDark ? colors.notteText : colors.ink;
        borderColor = isDark ? colors.notteOutline : colors.ink;
      case StickerButtonVariant.danger:
        bg = isDark ? colors!.rossoLight : colors!.rosso;
        fg = isDark ? colors.notte : Colors.white;
        borderColor = isDark ? colors.rossoLight : colors.rosso;
      case StickerButtonVariant.text:
        bg = Colors.transparent;
        fg = isDark ? colors!.notteText : colors!.ink;
        borderColor = Colors.transparent;
    }

    final double opacity = enabled ? 1.0 : 0.38;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel ?? tooltip ?? '',
      child: Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bg.withOpacity(opacity),
              shape: BoxShape.circle,
              border: Border.all(color: borderColor.withOpacity(opacity), width: 2),
            ),
            child: Icon(icon, size: 24, color: fg.withOpacity(opacity)),
          ),
        ),
      ),
    );
  }
}