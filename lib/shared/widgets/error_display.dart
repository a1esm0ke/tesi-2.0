import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/design_tokens.dart';

class ErrorDisplay extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  const ErrorDisplay({
    required this.message,
    super.key,
    this.onRetry,
    this.retryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceL),
      decoration: BoxDecoration(
        color: DesignTokens.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        border: Border.all(color: DesignTokens.error.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.error_outline,
            size: 48,
            color: DesignTokens.error,
          ).animate().shake(duration: const Duration(milliseconds: 500)),
          const SizedBox(height: DesignTokens.spaceM),
          const Text(
            'Ops!',
            style: TextStyle(
              fontFamily: DesignTokens.fontFamily,
              fontSize: DesignTokens.fontSizeL,
              fontWeight: FontWeight.w700,
              color: DesignTokens.error,
            ),
          ),
          const SizedBox(height: DesignTokens.spaceS),
          Text(
            message,
            style: const TextStyle(
              fontFamily: DesignTokens.fontFamily,
              fontSize: DesignTokens.fontSizeM,
              color: DesignTokens.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: DesignTokens.spaceM),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel ?? 'Riprova'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DesignTokens.error,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: DesignTokens.animNormal).slideY(begin: 0.2);
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onAction;
  final String? actionLabel;
  final IconData? actionIcon;

  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.onAction,
    this.actionLabel,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(DesignTokens.spaceL),
              decoration: BoxDecoration(
                color: DesignTokens.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: DesignTokens.primary,
              ),
            ).animate().scale(
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut),
            const SizedBox(height: DesignTokens.spaceL),
            Text(
              title,
              style: const TextStyle(
                fontFamily: DesignTokens.fontFamily,
                fontSize: DesignTokens.fontSizeXL,
                fontWeight: FontWeight.w700,
                color: DesignTokens.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.spaceS),
            Text(
              message,
              style: const TextStyle(
                fontFamily: DesignTokens.fontFamily,
                fontSize: DesignTokens.fontSizeM,
                color: DesignTokens.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null && actionLabel != null) ...<Widget>[
              const SizedBox(height: DesignTokens.spaceL),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.add),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DesignTokens.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ).animate().fadeIn(duration: DesignTokens.animNormal),
    );
  }
}

