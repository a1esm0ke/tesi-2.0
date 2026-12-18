import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/design_tokens.dart';

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isPrimary;
  final bool fullWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AppButton({
    required this.label,
    super.key,
    this.icon,
    this.onTap,
    this.isLoading = false,
    this.isPrimary = true,
    this.fullWidth = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = backgroundColor ??
        (isPrimary ? DesignTokens.primary : DesignTokens.surface);
    final Color fgColor =
        foregroundColor ?? (isPrimary ? Colors.white : DesignTokens.primary);

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ButtonStyle(
          backgroundColor:
              WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.disabled)) {
              return bgColor.withOpacity(0.5);
            }
            return bgColor;
          }),
          foregroundColor:
              WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.disabled)) {
              return fgColor.withOpacity(0.5);
            }
            return fgColor;
          }),
          minimumSize: WidgetStateProperty.all(const Size.fromHeight(56)),
          padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusM),
              side: isPrimary
                  ? BorderSide.none
                  : const BorderSide(color: DesignTokens.primary, width: 2),
            ),
          ),
          elevation:
              WidgetStateProperty.all(isPrimary ? DesignTokens.elevationS : 0),
          textStyle: WidgetStateProperty.all(
            const TextStyle(
              fontFamily: DesignTokens.fontFamily,
              fontSize: DesignTokens.fontSizeM,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      )
          .animate(target: isLoading ? 0 : 1)
          .scale(duration: DesignTokens.animFast, curve: Curves.easeOut)
          .fadeIn(duration: DesignTokens.animFast),
    );
  }
}

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? color;
  final double size;

  const AppIconButton({
    required this.icon,
    super.key,
    this.onTap,
    this.tooltip,
    this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: size, color: color ?? DesignTokens.textPrimary),
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: DesignTokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
        ),
      ),
    )
        .animate()
        .scale(duration: DesignTokens.animFast)
        .fadeIn(duration: DesignTokens.animFast);
  }
}

