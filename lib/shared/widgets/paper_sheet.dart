import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import 'sticker_button.dart';

/// Themed bottom sheet builders + dialog helpers.
/// Rounded-top 20dp sheet container, drag handle 4x32, scrim ink 45%.
/// No nested cards inside sheets.

class PaperSheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? minHeight;
  final double? maxHeight;
  final bool showDragHandle;
  final Color? backgroundColor;

  const PaperSheet({
    super.key,
    required this.child,
    this.padding,
    this.minHeight,
    this.maxHeight,
    this.showDragHandle = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? (isDark ? colors!.notteSurface : colors!.card);
    final handleColor = isDark ? colors!.notteOutline : DesignTokens.paperDeep;

    return Container(
      constraints: BoxConstraints(
        minHeight: minHeight ?? 100,
        maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusL)),
        border: Border.all(
          color: isDark ? (colors?.notteText ?? DesignTokens.notteText).withOpacity(0.22) : DesignTokens.ink,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : DesignTokens.ink).withOpacity(isDark ? 0.35 : 0.14),
            offset: const Offset(0, -4),
            blurRadius: 18,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDragHandle) ...[
            const SizedBox(height: DesignTokens.spaceS),
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: handleColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: DesignTokens.spaceS),
          ],
          Flexible(
            child: SingleChildScrollView(
              padding: padding ?? const EdgeInsets.all(DesignTokens.spaceL),
              child: child,
            ),
          ),
          // Safe area bottom padding handled by showModalBottomSheet
        ],
      ),
    );
  }
}

/// Show a PaperSheet as a modal bottom sheet.
Future<T?> showPaperSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  final colors = Theme.of(context).extension<AlbumColors>();
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    backgroundColor: Colors.transparent,
    barrierColor: (isDark ? Colors.black : DesignTokens.ink).withOpacity(0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusL)),
    ),
    builder: (context) => builder(context),
  );
}

/// Themed alert dialog using PaperSheet styling.
Future<T?> showPaperDialog<T>({
  required BuildContext context,
  required Widget title,
  required Widget content,
  List<Widget>? actions,
  bool barrierDismissible = true,
}) {
  final colors = Theme.of(context).extension<AlbumColors>();
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => Dialog(
      backgroundColor: isDark ? colors!.notteSurface : colors!.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        side: BorderSide(
          color: isDark ? colors.notteText.withOpacity(0.22) : DesignTokens.ink,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle(
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeTitleL,
                fontWeight: FontWeight.w700,
                color: isDark ? colors.notteText : colors.ink,
              ),
              child: title,
            ),
            const SizedBox(height: DesignTokens.spaceM),
            DefaultTextStyle(
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeBodyM,
                fontWeight: FontWeight.w500,
                color: isDark ? colors.notteText : colors.ink,
              ),
              child: content,
            ),
            if (actions != null && actions.isNotEmpty) ...[
              const SizedBox(height: DesignTokens.spaceL),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Confirmation dialog with primary/secondary StickerButtons.
Future<bool> confirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Conferma',
  String cancelText = 'Annulla',
  bool destructive = false,
}) async {
  final result = await showPaperDialog<bool>(
    context: context,
    title: Text(title),
    content: Text(message),
    actions: [
      StickerButton(
        label: cancelText,
        variant: StickerButtonVariant.outlined,
        onPressed: () => Navigator.pop(context, false),
      ),
      const SizedBox(width: DesignTokens.spaceS),
      StickerButton(
        label: confirmText,
        variant: destructive ? StickerButtonVariant.danger : StickerButtonVariant.primary,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
  return result ?? false;
}